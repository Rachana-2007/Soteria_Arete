"""
FastAPI application for Soteria Arete backend.

This module creates and configures the FastAPI application with CORS middleware,
API routes, static file serving (production mode), and logging configuration.
"""

import logging
import os
from pathlib import Path
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import JSONResponse, FileResponse
from fastapi.exceptions import RequestValidationError

from config import Config
from routes.tracker import router as tracker_router


# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    datefmt='%Y-%m-%d %H:%M:%S'
)

logger = logging.getLogger(__name__)


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Lifespan context manager for startup and shutdown events."""
    # Startup
    config = Config.from_env()
    
    # Log startup information
    port = os.getenv("PORT", "3000")
    logger.info(f"Starting Soteria Arete Backend Server")
    logger.info(f"Server URL: http://0.0.0.0:{port}")
    logger.info(f"Production mode: {config.is_production()}")
    
    # Log SMS service mode
    if config.get_twilio_config():
        logger.info("SMS service: Real Twilio mode")
    else:
        logger.info("SMS service: Simulated mode")
    
    yield
    
    # Shutdown
    logger.info("Shutting down Soteria Arete Backend Server")


def create_app() -> FastAPI:
    """Create and configure FastAPI application.
    
    Returns:
        Configured FastAPI application instance
    """
    app = FastAPI(
        title="Soteria Arete Backend",
        description="Backend API for Soteria Arete claim tracking system",
        version="1.0.0",
        lifespan=lifespan
    )
    
    # Configure CORS middleware
    configure_cors(app)
    
    # Register API routes
    app.include_router(tracker_router)
    
    # Add global exception handlers
    add_exception_handlers(app)
    
    # Configure static file serving for production mode
    config = Config.from_env()
    if config.is_production():
        configure_static_files(app)
    
    return app


def configure_cors(app: FastAPI) -> None:
    """Configure CORS middleware for frontend communication.
    
    Args:
        app: FastAPI application instance
    """
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"],  # In production, restrict to specific origins
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )
    logger.info("CORS middleware configured")


def configure_static_files(app: FastAPI) -> None:
    """Configure static file serving for production mode.
    
    Serves built frontend files from the dist directory and implements
    SPA fallback routing for non-API routes.
    
    Args:
        app: FastAPI application instance
    """
    dist_path = Path("dist")
    
    if not dist_path.exists():
        logger.warning(f"Static files directory '{dist_path}' not found. Static file serving disabled.")
        return
    
    # Mount static files (but not at root yet, to allow API routes to take precedence)
    app.mount("/assets", StaticFiles(directory=dist_path / "assets"), name="assets")
    
    # Add SPA fallback route for non-API routes
    @app.get("/{full_path:path}")
    async def spa_fallback(full_path: str):
        """Serve index.html for all non-API routes (SPA fallback).
        
        Args:
            full_path: The requested path
            
        Returns:
            index.html file response
        """
        # Don't intercept API routes
        if full_path.startswith("api/"):
            return JSONResponse(
                status_code=404,
                content={"error": "Not found"}
            )
        
        # Check if file exists in dist directory
        file_path = dist_path / full_path
        if file_path.is_file():
            return FileResponse(file_path)
        
        # Serve index.html for SPA routing
        index_path = dist_path / "index.html"
        if index_path.exists():
            return FileResponse(index_path)
        
        return JSONResponse(
            status_code=404,
            content={"error": "Not found"}
        )
    
    logger.info(f"Static file serving configured for production mode (directory: {dist_path})")


def add_exception_handlers(app: FastAPI) -> None:
    """Add global exception handlers for unexpected errors.
    
    Args:
        app: FastAPI application instance
    """
    
    @app.exception_handler(RequestValidationError)
    async def validation_exception_handler(request: Request, exc: RequestValidationError):
        """Handle request validation errors.
        
        Args:
            request: The incoming request
            exc: The validation exception
            
        Returns:
            JSON error response with 400 status
        """
        logger.warning(f"Validation error: {exc.errors()}")
        return JSONResponse(
            status_code=400,
            content={"error": "Invalid request format"}
        )
    
    @app.exception_handler(Exception)
    async def global_exception_handler(request: Request, exc: Exception):
        """Handle unexpected errors.
        
        Args:
            request: The incoming request
            exc: The exception
            
        Returns:
            JSON error response with 500 status
        """
        logger.error(f"Unexpected error: {exc}", exc_info=True)
        
        # Don't expose internal error details in production
        config = Config.from_env()
        if config.is_production():
            return JSONResponse(
                status_code=500,
                content={"error": "Internal server error"}
            )
        else:
            return JSONResponse(
                status_code=500,
                content={"error": f"Internal server error: {str(exc)}"}
            )
    
    logger.info("Global exception handlers configured")


# Create application instance
app = create_app()


if __name__ == "__main__":
    import uvicorn
    
    port = int(os.getenv("PORT", "3000"))
    uvicorn.run(
        "server:app",
        host="0.0.0.0",
        port=port,
        reload=not Config.from_env().is_production()
    )

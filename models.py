"""
Data models for the Soteria Arete backend API.

This module defines Pydantic models for request/response validation
and internal data structures used throughout the application.
"""

from pydantic import BaseModel, Field


class TrackerRequest(BaseModel):
    """
    Request model for /api/send-tracker endpoint.
    
    Attributes:
        aadhaar: 12-digit Aadhaar identification number
    """
    aadhaar: str = Field(..., description="12-digit Aadhaar identification number")
    
    model_config = {
        "json_schema_extra": {
            "example": {
                "aadhaar": "123456789012"
            }
        }
    }


class TrackerResponse(BaseModel):
    """
    Success response model for /api/send-tracker endpoint.
    
    Attributes:
        success: Whether the operation was successful
        message: Human-readable status message
        trackerNumber: Optional tracker number (included in simulated mode)
    """
    success: bool = Field(..., description="Whether the operation was successful")
    message: str = Field(..., description="Human-readable status message")
    trackerNumber: str | None = Field(None, description="Tracker number (simulated mode)")
    
    model_config = {
        "json_schema_extra": {
            "example": {
                "success": True,
                "message": "Tracker number sent via SMS",
                "trackerNumber": "SA-882341"
            }
        }
    }


class ErrorResponse(BaseModel):
    """
    Error response model for API endpoints.
    
    Attributes:
        error: Descriptive error message
    """
    error: str = Field(..., description="Descriptive error message")
    
    model_config = {
        "json_schema_extra": {
            "example": {
                "error": "Invalid Aadhaar number"
            }
        }
    }


class SMSConfig(BaseModel):
    """
    Configuration model for Twilio SMS service.
    
    Attributes:
        account_sid: Twilio account SID
        auth_token: Twilio authentication token
        phone_number: Twilio phone number for sending SMS
    """
    account_sid: str = Field(..., description="Twilio account SID")
    auth_token: str = Field(..., description="Twilio authentication token")
    phone_number: str = Field(..., description="Twilio phone number for sending SMS")


class SMSResult(BaseModel):
    """
    Result model for SMS sending operations.
    
    Attributes:
        success: Whether the SMS was sent successfully
        message: Human-readable status message
        tracker_number: Optional tracker number (included in simulated mode)
    """
    success: bool = Field(..., description="Whether the SMS was sent successfully")
    message: str = Field(..., description="Human-readable status message")
    tracker_number: str | None = Field(None, description="Tracker number (simulated mode)")

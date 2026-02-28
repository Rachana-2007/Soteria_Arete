"""Configuration module for loading environment variables."""

import os
from typing import Optional
from dotenv import load_dotenv
from pydantic import BaseModel


class SMSConfig(BaseModel):
    """Twilio SMS configuration."""
    account_sid: str
    auth_token: str
    phone_number: str


class Config:
    """Application configuration loaded from environment variables."""
    
    def __init__(
        self,
        twilio_account_sid: Optional[str] = None,
        twilio_auth_token: Optional[str] = None,
        twilio_phone_number: Optional[str] = None,
        gemini_api_key: Optional[str] = None,
        node_env: Optional[str] = None,
    ):
        """Initialize configuration with environment variables.
        
        Args:
            twilio_account_sid: Twilio account SID
            twilio_auth_token: Twilio authentication token
            twilio_phone_number: Twilio phone number for sending SMS
            gemini_api_key: Gemini API key
            node_env: Node environment (production, development, etc.)
        """
        self.twilio_account_sid = twilio_account_sid
        self.twilio_auth_token = twilio_auth_token
        self.twilio_phone_number = twilio_phone_number
        self.gemini_api_key = gemini_api_key
        self.node_env = node_env
    
    @classmethod
    def from_env(cls) -> "Config":
        """Load configuration from environment variables.
        
        Returns:
            Config instance with values loaded from environment
        """
        load_dotenv()
        
        return cls(
            twilio_account_sid=os.getenv("TWILIO_ACCOUNT_SID"),
            twilio_auth_token=os.getenv("TWILIO_AUTH_TOKEN"),
            twilio_phone_number=os.getenv("TWILIO_PHONE_NUMBER"),
            gemini_api_key=os.getenv("GEMINI_API_KEY"),
            node_env=os.getenv("NODE_ENV"),
        )
    
    def is_production(self) -> bool:
        """Check if running in production mode.
        
        Returns:
            True if NODE_ENV is set to "production", False otherwise
        """
        return self.node_env == "production"
    
    def get_twilio_config(self) -> Optional[SMSConfig]:
        """Get Twilio configuration if all credentials are available.
        
        Returns:
            SMSConfig if all Twilio credentials are set, None otherwise
        """
        if (
            self.twilio_account_sid
            and self.twilio_auth_token
            and self.twilio_phone_number
        ):
            return SMSConfig(
                account_sid=self.twilio_account_sid,
                auth_token=self.twilio_auth_token,
                phone_number=self.twilio_phone_number,
            )
        return None

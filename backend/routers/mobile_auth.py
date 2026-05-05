"""
Sign in with Apple authentication for the iOS app.
Extends the existing auth.py with Apple-specific flow.
"""

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional
import jwt
import httpx
import time
import os

router = APIRouter(prefix="/api/v1/auth", tags=["auth"])

APPLE_PUBLIC_KEYS_URL = "https://appleid.apple.com/auth/keys"
APPLE_ISSUER = "https://appleid.apple.com"
APPLE_BUNDLE_ID = os.getenv("APPLE_BUNDLE_ID", "com.finanzas.app")
JWT_SECRET = os.getenv("JWT_SECRET", "change-me")


class AppleSignInRequest(BaseModel):
    identity_token: str
    name: Optional[str] = None


class AuthResponse(BaseModel):
    access_token: str
    refresh_token: str
    user: dict


@router.post("/apple", response_model=AuthResponse)
async def sign_in_with_apple(request: AppleSignInRequest):
    """
    Verify Apple identity token and create/update user.

    Flow:
    1. iOS app gets identityToken from ASAuthorizationAppleIDCredential
    2. We verify it against Apple's public keys
    3. Extract user info (sub = Apple user ID, email)
    4. Create or update user in database
    5. Return JWT access + refresh tokens
    """
    try:
        # Fetch Apple's public keys
        async with httpx.AsyncClient() as client:
            response = await client.get(APPLE_PUBLIC_KEYS_URL)
            apple_keys = response.json()

        # Decode the identity token header to find the right key
        header = jwt.get_unverified_header(request.identity_token)
        matching_key = None
        for key in apple_keys["keys"]:
            if key["kid"] == header["kid"]:
                matching_key = key
                break

        if not matching_key:
            raise HTTPException(status_code=401, detail="Invalid Apple identity token")

        # Construct public key and verify token
        public_key = jwt.algorithms.RSAAlgorithm.from_jwk(matching_key)
        decoded = jwt.decode(
            request.identity_token,
            public_key,
            algorithms=["RS256"],
            audience=APPLE_BUNDLE_ID,
            issuer=APPLE_ISSUER,
        )

        apple_user_id = decoded["sub"]
        email = decoded.get("email", f"{apple_user_id}@privaterelay.appleid.com")

        # TODO: Create or update user in database
        # user = upsert_user(apple_user_id=apple_user_id, email=email, name=request.name)

        # Generate JWT tokens
        access_token = jwt.encode(
            {
                "sub": str(apple_user_id),
                "email": email,
                "exp": int(time.time()) + 900,  # 15 minutes
                "type": "access",
            },
            JWT_SECRET,
            algorithm="HS256",
        )

        refresh_token = jwt.encode(
            {
                "sub": str(apple_user_id),
                "exp": int(time.time()) + 604800,  # 7 days
                "type": "refresh",
            },
            JWT_SECRET,
            algorithm="HS256",
        )

        return AuthResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            user={
                "id": 0,  # Replace with actual DB id
                "email": email,
                "name": request.name or "Usuario",
                "country": "MX",
                "primary_currency": "MXN",
            },
        )

    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="Apple token expired")
    except jwt.InvalidTokenError as e:
        raise HTTPException(status_code=401, detail=f"Invalid Apple token: {str(e)}")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Authentication error: {str(e)}")


@router.post("/refresh")
async def refresh_token(refresh_token: str):
    """Exchange a refresh token for new access + refresh tokens."""
    try:
        decoded = jwt.decode(refresh_token, JWT_SECRET, algorithms=["HS256"])
        if decoded.get("type") != "refresh":
            raise HTTPException(status_code=401, detail="Invalid token type")

        new_access = jwt.encode(
            {
                "sub": decoded["sub"],
                "email": decoded.get("email", ""),
                "exp": int(time.time()) + 900,
                "type": "access",
            },
            JWT_SECRET,
            algorithm="HS256",
        )

        new_refresh = jwt.encode(
            {
                "sub": decoded["sub"],
                "exp": int(time.time()) + 604800,
                "type": "refresh",
            },
            JWT_SECRET,
            algorithm="HS256",
        )

        return {"access_token": new_access, "refresh_token": new_refresh}

    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="Refresh token expired")
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid refresh token")

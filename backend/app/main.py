"""
SafeRoute - FastAPI Backend Entrypoint
"""
from contextlib import asynccontextmanager
from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from app.core.config import settings
from app.core.security import InMemoryRateLimiter
from app.api.v1 import api_router


@asynccontextmanager
async def lifespan(_: FastAPI):
    if settings.is_production():
        settings.validate_production_secrets()
    yield


app = FastAPI(
    title=settings.PROJECT_NAME,
    description="Backend API for SafeRoute – AI-Powered Women's Safety & Emergency Navigation",
    version="1.0.0",
    openapi_url=f"{settings.API_V1_STR}/openapi.json",
    docs_url=f"{settings.API_V1_STR}/docs",
    redoc_url=f"{settings.API_V1_STR}/redoc",
    lifespan=lifespan,
)

_rate_limiter = InMemoryRateLimiter(settings.RATE_LIMIT_REQUESTS_PER_MINUTE)


@app.middleware("http")
async def rate_limit_middleware(request: Request, call_next):
    # Never block health probes or OpenAPI docs
    path = request.url.path
    if path.startswith(f"{settings.API_V1_STR}/health") or path.endswith("/openapi.json"):
        return await call_next(request)
    client_host = request.client.host if request.client else "unknown"
    allowed, retry_after = _rate_limiter.check_and_record(client_host)
    if not allowed:
        return JSONResponse(
            status_code=429,
            content={"detail": "Rate limit exceeded. Please slow down and try again."},
            headers={"Retry-After": str(retry_after)},
        )
    return await call_next(request)


# Configure CORS: avoid allow_credentials=True with wildcard "*"
_allow_wildcard = "*" in settings.BACKEND_CORS_ORIGINS
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.BACKEND_CORS_ORIGINS,
    allow_credentials=not _allow_wildcard,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Root endpoint
@app.get("/")
def read_root():
    return {
        "message": "Welcome to SafeRoute API",
        "tagline": "Navigate with confidence. Reach help when it matters.",
        "docs": f"{settings.API_V1_STR}/docs",
        "health": f"{settings.API_V1_STR}/health"
    }

# Include API v1 router
app.include_router(api_router, prefix=settings.API_V1_STR)

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("app.main:app", host=settings.HOST, port=settings.PORT, reload=True)

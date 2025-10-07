from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import uvicorn

app = FastAPI(
    title="NMGL ML API",
    description="Machine Learning and Analytics service for NMGL",
    version="0.1.0"
)

# CORS configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Configure properly in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "service": "nmgl-ml-api",
        "version": "0.1.0"
    }

@app.get("/")
async def root():
    return {
        "message": "NMGL ML API",
        "docs": "/docs"
    }

# Future routes will be added here
# app.include_router(ml.router, prefix="/ml", tags=["ml"])
# app.include_router(analytics.router, prefix="/analytics", tags=["analytics"])
# app.include_router(export.router, prefix="/export", tags=["export"])

if __name__ == "__main__":
    uvicorn.run(
        "app.main:app",
        host="127.0.0.1",
        port=8001,
        reload=True,
        log_level="info"
    )

from sqlalchemy import Column, Integer, String, ForeignKey, DateTime
from sqlalchemy.dialects.postgresql import JSONB
from pgvector.sqlalchemy import Vector
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship
from app.core.database import Base

class Resource(Base):
    __tablename__ = "resources"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    type = Column(String, nullable=False)
    title = Column(String, nullable=False)
    source_url = Column(String)
    content = Column(String)
    summary = Column(String)
    status = Column(String, default="ready") # Defaults to ready for Phase 3
    embedding = Column(Vector(384))
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    projects = relationship("Project", secondary="project_resources", back_populates="resources")
    collections = relationship("Collection", secondary="collection_resources", back_populates="resources")

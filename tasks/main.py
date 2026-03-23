#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Tasks 任务管理系统 - FastAPI 后端
"""

from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import HTMLResponse, JSONResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates
from pydantic import BaseModel
from typing import List, Optional, Dict, Any
import json
import os
from datetime import datetime

from task_manager import task_manager

app = FastAPI(title="Tasks 任务管理系统", version="1.0.0")

# 模板配置
import os
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
templates = Jinja2Templates(directory=os.path.join(BASE_DIR, "templates"))

# 数据模型
class TaskCreate(BaseModel):
    title: str
    description: str = ""
    category: str = "general"
    objective: str = ""
    assignee: List[str] = []
    priority: str = "P2"
    due_at: Optional[str] = None
    estimated_hours: Optional[float] = None
    parent_task_id: Optional[str] = None
    dependencies: List[str] = []
    objective: str = ""

class TaskUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    category: Optional[str] = None
    objective: Optional[str] = None
    assignee: Optional[List[str]] = None
    priority: Optional[str] = None
    status: Optional[str] = None
    progress: Optional[int] = None
    due_at: Optional[str] = None
    estimated_hours: Optional[float] = None

class TaskResponse(BaseModel):
    task: Dict[str, Any]

# 首页
@app.get("/")
async def index(request: Request):
    """任务看板首页"""
    return templates.TemplateResponse(request=request, name="index.html")

# API 路由
@app.get("/api/tasks")
async def list_tasks(
    category: Optional[str] = None,
    status: Optional[str] = None,
    assignee: Optional[str] = None,
    parent_task_id: Optional[str] = None
):
    """列出任务，支持筛选"""
    tasks = task_manager.list_tasks(
        category=category,
        status=status,
        assignee=assignee,
        parent_task_id=parent_task_id
    )
    return {"tasks": tasks, "count": len(tasks)}

@app.get("/api/tasks/{task_id}")
async def get_task(task_id: str):
    """获取单个任务详情"""
    task = task_manager.get_task(task_id)
    if not task:
        raise HTTPException(status_code=404, detail="任务不存在")
    return {"task": task}

@app.post("/api/tasks")
async def create_task(task_data: TaskCreate):
    """创建新任务"""
    task = task_manager.create_task(
        title=task_data.title,
        description=task_data.description,
        category=task_data.category,
        objective=task_data.objective,
        assignee=task_data.assignee,
        priority=task_data.priority,
        due_at=task_data.due_at,
        estimated_hours=task_data.estimated_hours,
        parent_task_id=task_data.parent_task_id,
        dependencies=task_data.dependencies
    )
    return {"task": task, "message": "任务创建成功"}

@app.put("/api/tasks/{task_id}")
async def update_task(task_id: str, updates: TaskUpdate):
    """更新任务"""
    update_dict = updates.dict(exclude_unset=True)
    task = task_manager.update_task(task_id, update_dict)
    if not task:
        raise HTTPException(status_code=404, detail="任务不存在")
    return {"task": task, "message": "任务更新成功"}

@app.delete("/api/tasks/{task_id}")
async def delete_task(task_id: str):
    """删除任务"""
    success = task_manager.delete_task(task_id)
    if not success:
        raise HTTPException(status_code=404, detail="任务不存在")
    return {"message": "任务删除成功"}

@app.get("/api/tasks/tree/{root_task_id}")
async def get_task_tree(root_task_id: Optional[str] = None):
    """获取任务树结构"""
    tree = task_manager.get_task_tree(root_task_id)
    return {"tree": tree}

@app.get("/api/overdue")
async def get_overdue_tasks():
    """获取逾期任务"""
    tasks = task_manager.get_overdue_tasks()
    return {"overdue_tasks": tasks, "count": len(tasks)}

@app.get("/api/upcoming")
async def get_upcoming_tasks(days: int = 3):
    """获取临期任务"""
    tasks = task_manager.get_upcoming_tasks(days)
    return {"upcoming_tasks": tasks, "count": len(tasks)}

@app.get("/api/stats")
async def get_stats():
    """获取统计信息"""
    total = len(task_manager.data["tasks"])
    status_counts = {}
    category_counts = {}
    priority_counts = {}
    
    for task in task_manager.data["tasks"]:
        status = task.get("status", "unknown")
        status_counts[status] = status_counts.get(status, 0) + 1
        
        category = task.get("category", "uncategorized")
        category_counts[category] = category_counts.get(category, 0) + 1
        
        priority = task.get("priority", "unknown")
        priority_counts[priority] = priority_counts.get(priority, 0) + 1
    
    overdue = len(task_manager.get_overdue_tasks())
    
    return {
        "total_tasks": total,
        "by_status": status_counts,
        "by_category": category_counts,
        "by_priority": priority_counts,
        "overdue_count": overdue,
        "last_updated": task_manager.data["metadata"]["last_updated"]
    }

# 健康检查
@app.get("/health")
async def health_check():
    return {"status": "healthy", "service": "tasks"}

if __name__ == "__main__":
    import uvicorn
    print("🚀 Tasks 任务管理系统启动中...")
    print(f"📊 当前任务数：{len(task_manager.data['tasks'])}")
    uvicorn.run(app, host="0.0.0.0", port=18888)
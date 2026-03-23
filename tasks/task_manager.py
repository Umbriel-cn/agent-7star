#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Tasks 任务管理系统 - 核心管理器
"""

import json
import os
import uuid
from datetime import datetime
from typing import Dict, List, Optional, Any

class TaskManager:
    def __init__(self, data_file: str = "/home/admin/.openclaw/workspace/tasks/tasks.json"):
        self.data_file = data_file
        self.data = self._load_data()
        
    def _load_data(self) -> Dict:
        """加载任务数据"""
        if os.path.exists(self.data_file):
            with open(self.data_file, 'r', encoding='utf-8') as f:
                return json.load(f)
        return {
            "metadata": {
                "version": "1.0",
                "created_at": datetime.now().strftime("%Y-%m-%dT%H:%M:%S+08:00"),
                "last_updated": datetime.now().strftime("%Y-%m-%dT%H:%M:%S+08:00"),
                "task_counter": 0
            },
            "tasks": []
        }
    
    def _save_data(self):
        """保存任务数据"""
        self.data["metadata"]["last_updated"] = datetime.now().strftime("%Y-%m-%dT%H:%M:%S+08:00")
        with open(self.data_file, 'w', encoding='utf-8') as f:
            json.dump(self.data, f, ensure_ascii=False, indent=2)
    
    def generate_task_id(self) -> str:
        """生成唯一任务ID：tsk_YYYYMMDD_XXX"""
        date_str = datetime.now().strftime("%Y%m%d")
        counter = self.data["metadata"]["task_counter"] + 1
        self.data["metadata"]["task_counter"] = counter
        return f"tsk_{date_str}_{counter:03d}"
    
    def create_task(self, title: str, description: str = "", category: str = "general",
                   assignee: List[str] = None, priority: str = "P2", 
                   due_at: str = None, estimated_hours: float = None,
                   parent_task_id: str = None, dependencies: List[str] = None,
                   objective: str = "") -> Dict:
        """创建新任务"""
        task = {
            "task_id": self.generate_task_id(),
            "title": title,
            "description": description,
            "category": category,
            "objective": objective,
            "assignee": assignee or [],
            "priority": priority,
            "status": "pending",
            "progress": 0,
            "created_at": datetime.now().strftime("%Y-%m-%dT%H:%M:%S+08:00"),
            "due_at": due_at,
            "estimated_hours": estimated_hours,
            "parent_task_id": parent_task_id,
            "subtasks": [],
            "dependencies": dependencies or [],
            "documents": [],
            "logs": [{
                "time": datetime.now().strftime("%H:%M"),
                "agent": "承影",
                "action": "task_created",
                "details": f"任务创建，标题：{title}"
            }],
            "reports": []
        }
        
        self.data["tasks"].append(task)
        
        # 如果存在父任务，更新父任务的subtasks列表
        if parent_task_id:
            parent = self.get_task(parent_task_id)
            if parent:
                parent["subtasks"].append(task["task_id"])
                self._update_task_in_list(parent)
        
        self._save_data()
        return task
    
    def get_task(self, task_id: str) -> Optional[Dict]:
        """根据ID获取任务"""
        for task in self.data["tasks"]:
            if task["task_id"] == task_id:
                return task
        return None
    
    def update_task(self, task_id: str, updates: Dict[str, Any]) -> Optional[Dict]:
        """更新任务"""
        task = self.get_task(task_id)
        if not task:
            return None
        
        # 更新字段
        for key, value in updates.items():
            if key not in ["task_id", "created_at", "logs"]:  # 不允许修改这些字段
                task[key] = value
        
        # 添加更新日志
        task["logs"].append({
            "time": datetime.now().strftime("%H:%M"),
            "agent": "系统",
            "action": "task_updated",
            "details": f"更新字段：{', '.join(updates.keys())}"
        })
        
        self._update_task_in_list(task)
        self._save_data()
        return task
    
    def _update_task_in_list(self, updated_task: Dict):
        """在任务列表中更新任务"""
        for i, task in enumerate(self.data["tasks"]):
            if task["task_id"] == updated_task["task_id"]:
                self.data["tasks"][i] = updated_task
                break
    
    def delete_task(self, task_id: str) -> bool:
        """删除任务"""
        task = self.get_task(task_id)
        if not task:
            return False
        
        # 如果是子任务，从父任务中移除
        if task.get("parent_task_id"):
            parent = self.get_task(task["parent_task_id"])
            if parent and task_id in parent["subtasks"]:
                parent["subtasks"].remove(task_id)
                self._update_task_in_list(parent)
        
        # 删除任务本身
        self.data["tasks"] = [t for t in self.data["tasks"] if t["task_id"] != task_id]
        self._save_data()
        return True
    
    def list_tasks(self, category: str = None, status: str = None, 
                  assignee: str = None, parent_task_id: str = None) -> List[Dict]:
        """列出任务，支持筛选"""
        result = []
        for task in self.data["tasks"]:
            if category and task.get("category") != category:
                continue
            if status and task.get("status") != status:
                continue
            if assignee and assignee not in task.get("assignee", []):
                continue
            if parent_task_id and task.get("parent_task_id") != parent_task_id:
                continue
            result.append(task)
        return result
    
    def get_task_tree(self, root_task_id: str = None) -> Dict:
        """获取任务树结构"""
        if root_task_id:
            root = self.get_task(root_task_id)
            if not root:
                return {}
            return self._build_subtree(root)
        else:
            # 返回所有根任务（没有父任务的任务）
            roots = [t for t in self.data["tasks"] if not t.get("parent_task_id")]
            return [self._build_subtree(root) for root in roots]
    
    def _build_subtree(self, task: Dict) -> Dict:
        """构建子树"""
        result = task.copy()
        if task.get("subtasks"):
            result["children"] = []
            for subtask_id in task["subtasks"]:
                subtask = self.get_task(subtask_id)
                if subtask:
                    result["children"].append(self._build_subtree(subtask))
        return result
    
    def add_log(self, task_id: str, agent: str, action: str, details: str = ""):
        """添加任务日志"""
        task = self.get_task(task_id)
        if task:
            task["logs"].append({
                "time": datetime.now().strftime("%H:%M"),
                "agent": agent,
                "action": action,
                "details": details
            })
            self._save_data()
    
    def add_document(self, task_id: str, doc_name: str, doc_path: str, doc_type: str = "file"):
        """添加任务文档"""
        task = self.get_task(task_id)
        if task:
            task["documents"].append({
                "name": doc_name,
                "path": doc_path,
                "type": doc_type,
                "added_at": datetime.now().strftime("%Y-%m-%dT%H:%M:%S+08:00")
            })
            self._save_data()
    
    def get_overdue_tasks(self) -> List[Dict]:
        """获取逾期任务"""
        now = datetime.now()
        overdue = []
        for task in self.data["tasks"]:
            if task.get("status") not in ["completed", "blocked"] and task.get("due_at"):
                due = datetime.strptime(task["due_at"], "%Y-%m-%dT%H:%M:%S+08:00")
                if due < now:
                    overdue.append(task)
        return overdue
    
    def get_upcoming_tasks(self, days: int = 3) -> List[Dict]:
        """获取临期任务（未来N天内）"""
        now = datetime.now()
        upcoming = []
        for task in self.data["tasks"]:
            if task.get("status") not in ["completed", "blocked"] and task.get("due_at"):
                due = datetime.strptime(task["due_at"], "%Y-%m-%dT%H:%M:%S+08:00")
                days_left = (due - now).days
                if 0 <= days_left <= days:
                    task["days_left"] = days_left
                    upcoming.append(task)
        return sorted(upcoming, key=lambda x: x["days_left"])

# 全局实例
task_manager = TaskManager()

if __name__ == "__main__":
    # 测试
    print("Tasks 任务管理器已加载")
    print(f"当前任务数：{len(task_manager.data['tasks'])}")
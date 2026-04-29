# 智能问答客服系统 (AI Customer Service System)

本项目旨在开发一款智能问答客服系统，支持单聊、群聊等基础聊天场景，可接入OpenAI接口风格的大模型，基于大模型创建多类型数字员工，配置并调用多种Function能力。系统分为三个独立项目：用户端（User Frontend）、管理端（Admin Frontend）和后台（Backend），实现功能闭环、权限清晰、性能达标，预留后续扩展接口，满足用户智能交互及管理需求。

## 目录结构规划

```
QA2/
├── backend/            # 后台项目 (Python, FastAPI)
├── user_frontend/      # 用户端项目 (React)
├── admin_frontend/     # 管理端项目 (React)
└── README.md           # 项目介绍文档
```

## 功能详情

### 1. 用户端 (user_frontend)
* **技术栈**: React
* **功能列表**:
  * 用户登录与注册。
  * 聊天室管理：查看已有聊天室、创建聊天室。
  * 聊天功能：进入聊天室群聊，点击好友私聊。
  * 聊天室分享：创建聊天室后可添加好友或生成分享链接供他人加入。
  * 好友管理：添加、删除、修改好友信息。

### 2. 管理端 (admin_frontend)
* **技术栈**: React
* **功能列表**:
  * 用户管理：查看所有用户信息，封禁和启用账号。
  * 聊天信息管理：查看聊天内容，通过AI自动分析敏感数据并产出数据分析大屏。
  * 大模型管理：管理基于OpenAI接口风格的大模型（添加、删除、修改）。
  * 模型工具管理：创建可供模型调用的Function（工具）。
  * 数字员工管理：基于大模型配置数字员工，设置系统提示词及可调用的工具。

### 3. 后台 (backend)
* **技术栈**: Python, FastAPI, SQLite (预留数据库迁移接口)
* **功能列表**:
  * 为用户端和管理端提供RESTful API接口。
  * 用户认证与权限管理。
  * WebSocket 支持，实现实时聊天功能。
  * 数据库访问层封装，便于未来从SQLite迁移到MySQL/PostgreSQL等其他数据库。

## 快速开始

本项目包含三个独立子项目，请分别进入对应目录按照各自的 README 指引进行启动。

### 后台启动
```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows 下使用 venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload
```

### 用户端启动
```bash
cd user_frontend
npm install
npm start
```

### 管理端启动
```bash
cd admin_frontend
npm install
npm start
```

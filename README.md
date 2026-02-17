# 📌 Task Manager API

A Ruby on Rails API-only application for managing tasks with **JWT authentication**, **role-based authorization**, **caching**, and **optimized queries**.

![Ruby](https://img.shields.io/badge/Ruby-3.4.7-red)
![Rails](https://img.shields.io/badge/Rails-8.1.1-red)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-blue)
![JWT](https://img.shields.io/badge/JWT-Authentication-green)
![Pundit](https://img.shields.io/badge/Pundit-Authorization-orange)

---

## 📋 Table of Contents

- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Data Models](#-data-models)
- [Setup Instructions](#-setup-instructions)
- [Authentication](#-authentication)
- [API Endpoints](#-api-endpoints)
- [Authorization](#-authorization)
- [Query Optimization](#-query-optimization)
- [Caching](#-caching)
- [Error Handling](#-error-handling)
- [Service Object](#-service-object)
- [Testing Flow](#-testing-flow)
- [Design Decisions](#-design-decisions)
- [License](#-license)

---

## 🚀 Features

- 🔐 **JWT-based Authentication**
- 👥 **Role-Based Access Control** (Admin / User)
- ✅ **Task CRUD Operations**
- 📄 **Pagination** via Kaminari
- ⚡ **Query Optimization** (`includes` + `select`)
- 🗄️ **Caching** (GET /tasks per user + page)
- ❌ **Proper HTTP Error Handling**
- 🧩 **Service Object** for Task Statistics
- 🏗️ **Clean API Structure**

---

## 🛠 Tech Stack

| Technology | Purpose |
|------------|---------|
| **Ruby 3.4.7** | Language |
| **Rails 8.1.1** (API mode) | Framework |
| **PostgreSQL** | Database |
| **JWT** | Stateless authentication |
| **bcrypt** | Password hashing |
| **Pundit** | Role-based authorization |
| **Kaminari** | Pagination |

---

## 📦 Data Models

### 👤 User

| Field | Type |
|-------|------|
| `name` | string |
| `email` | string (unique) |
| `password_digest` | string |
| `role` | enum (`admin`, `user`) |
| `auth_token` | string |

### 📋 Task

| Field | Type |
|-------|------|
| `title` | string |
| `description` | text |
| `status` | enum (`pending`, `completed`) |
| `due_date` | datetime |
| `user_id` | foreign key |

---

## ▶️ Setup Instructions

### Prerequisites

- Ruby 3.4.7
- Rails 8.1.1
- PostgreSQL
- Bundler

### Installation

#### 1. Clone the Repository

```bash
git clone https://github.com/nishkarshh013/task_management.git
cd task_manager
```

#### 2. Install Dependencies

```bash
bundle install
```

#### 3. Setup Database

```bash
rails db:create
rails db:migrate
```

#### 4. Start the Server

```bash
rails s
```

Server runs at 👉 **http://localhost:3000**

---

## 🔐 Authentication

JWT token-based authentication is used throughout the API.

All protected routes require the following header:

```http
Authorization: Bearer <JWT_TOKEN>
```

The token is returned on **signup** and **login**.

---

## 🔗 API Endpoints

### 🔹 Authentication

#### `POST /signup`

Create a new user account.

**Request:**
```bash
curl -X POST http://localhost:3000/signup \
  -H "Content-Type: application/json" \
  -d '{
        "name": "Admin User",
        "email": "admin@example.com",
        "password": "password123",
        "role": "admin"
      }'
```

**Response:**
```json
{
  "auth_token": "JWT_TOKEN"
}
```

---

#### `POST /login`

Authenticate and receive a JWT token.

```bash
curl -X POST http://localhost:3000/login \
  -H "Content-Type: application/json" \
  -d '{
        "email": "admin@example.com",
        "password": "password123"
      }'
```

**Response:**
```json
{
  "auth_token": "JWT_TOKEN"
}
```

---

### 🔹 Tasks

#### `GET /tasks`

Retrieve paginated list of tasks.

- **Admin** → Sees all tasks
- **User** → Sees own tasks only

```bash
curl "http://localhost:3000/tasks?page=1&per_page=5" \
  -H "Authorization: Bearer <TOKEN>"
```

---

#### `GET /tasks/:id`

Retrieve a specific task.

- **Admin** → Any task
- **User** → Own tasks only

---

#### `POST /tasks`

Create a new task.

- **User** → Creates for self
- **Admin** → Creates for any user

```bash
curl -X POST http://localhost:3000/tasks \
  -H "Authorization: Bearer <TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{
        "title": "Task Title",
        "description": "Task description",
        "due_date": "2026-03-10T10:00:00"
      }'
```

---

#### `PUT /tasks/:id`

Update a task.

- **Admin** → Any task
- **User** → Own tasks only

---

#### `DELETE /tasks/:id`

Delete a task. **Admin only.**

---

### 🔹 Task Statistics

#### `GET /users/:id/task_stats`

Returns a breakdown of task counts for a user.

**Response:**
```json
{
  "total_tasks": 5,
  "completed_tasks": 2,
  "pending_tasks": 3,
  "overdue_tasks": 1
}
```

---

## 🧠 Authorization

Authorization is handled via **Pundit** with two roles:

| Role | Access |
|------|--------|
| **Admin** | Full access to all resources |
| **User** | Limited to own tasks only |

Controllers contain **no role logic** — all authorization is enforced through Pundit policies.

---

## ⚡ Query Optimization

The API is optimized to prevent common performance pitfalls:

- **`includes`** → Prevents N+1 queries
- **`select`** → Avoids unnecessary `SELECT *`

**Indexed Columns:**

| Column | Reason |
|--------|--------|
| `users.email` | Fast login lookups |
| `users.auth_token` | Fast token validation |
| `tasks.user_id` | Efficient user-task queries |
| `tasks.status` | Fast status filtering |
| `tasks.due_date` | Overdue task queries |

---

## 🗄 Caching

`GET /tasks` is cached per:

- **User**
- **Page**
- **Per page**

**Cache is invalidated on:**

- Task create
- Task update
- Task delete

> ⚠️ ActiveRecord objects are **not** cached directly — only serialized responses.

---

## ❌ Error Handling

All errors follow a consistent JSON format:

```json
{
  "error": "Error message"
}
```

| Status | Meaning |
|--------|---------|
| `401` | Unauthorized |
| `403` | Forbidden |
| `404` | Not Found |
| `422` | Validation Errors |

---

## 🧩 Service Object

### `TaskStatisticsService`

Encapsulates all task statistics logic, keeping the controller thin.

**Provides:**
- `total_tasks`
- `completed_tasks`
- `pending_tasks`
- `overdue_tasks`

---

## 🧪 Testing Flow

Follow this sequence to manually test the API:

1. **Signup Admin** → `POST /signup` with `role: admin`
2. **Signup User** → `POST /signup` with `role: user`
3. **Login** → `POST /login`, save JWT token
4. **Create Task** → `POST /tasks`
5. **Test RBAC** → Admin accesses user task, user tries admin task
6. **Test Pagination** → `GET /tasks?page=1&per_page=5`
7. **Test Forbidden** → User tries to delete a task (403 expected)
8. **Test Statistics** → `GET /users/:id/task_stats`

---

## 📌 Design Decisions

| Decision | Reason |
|----------|--------|
| **JWT Authentication** | Stateless, scalable, no session storage |
| **Pundit Authorization** | Clean, centralized RBAC |
| **Service Object** | Separation of concerns, testable logic |
| **API-only Rails** | Lightweight, focused backend |
| **Kaminari Pagination** | Prevents large payload responses |
| **Caching** | Reduces DB load on frequent reads |
| **Proper HTTP status codes** | REST compliance and client clarity |

---

## 📄 License

This project is for **evaluation and demo purposes**.

---

## 👨‍💻 Author

**Nishkarsh Sahu**  
Backend Ruby on Rails Developer

📧 Email: nishkarshsahu007@gmail.com  
💼 LinkedIn: [linkedin.com/in/nishkarsh-sahu-b54ba8193](https://www.linkedin.com/in/nishkarsh-sahu-b54ba8193/)  
🐙 GitHub: [@nishkarshh013](https://github.com/nishkarshh013)

---

**Built with 🔐 Security-First, ⚡ Performance-Focused Architecture**
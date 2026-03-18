# ⚔️ 剑刃打击 · Sword Strike

> 兰斯洛特专属技能：核心代码实现与攻坚

---

## 技能描述

本技能用于快速实现核心功能、攻克技术难点，是骑士团最强的"矛"。

**使用者**: 兰斯洛特 (lancelot)

**适用场景**:
- 核心业务逻辑实现
- 复杂算法编写
- 性能优化
- 紧急 bug 修复

---

## 使用方法

### 命令格式

```markdown
⚔️  剑刃打击

**目标**: {要实现的功能/要解决的问题}
**背景**: {相关背景信息}
**技术约束**: {如语言、框架等}
**验收标准**: {完成的标准}
```

### 输出格式

```markdown
⚔️  剑刃打击报告

## 任务分析
{任务分析和理解}

## 实现方案
{技术方案设计}

## 核心实现

### 文件 1: {路径}
```python
# 关键代码
```

### 文件 2: {路径}
...

## 测试情况
- 单元测试：{数量} 个
- 通过率：{百分比}

## 性能指标
- {指标 1}: {结果}
- {指标 2}: {结果}

## 后续建议
{优化建议或注意事项}
```

---

## 使用示例

### 示例 1：实现 JWT 认证

**输入**:
```markdown
⚔️  剑刃打击

**目标**: 实现用户认证模块
**背景**: 博客系统需要用户登录后才能发文
**技术约束**: FastAPI, JWT, bcrypt
**验收标准**:
- 支持注册/登录
- JWT token 有效期 7 天
- 密码 bcrypt 加密
- 完整的错误处理
```

**输出**:
```markdown
⚔️  剑刃打击报告

## 任务分析
需要实现完整的用户认证流程，包括注册、登录、token 管理。

## 实现方案
- 使用 PyJWT 生成/验证 token
- bcrypt 加密密码
- 中间件实现鉴权
- 自定义异常处理

## 核心实现

### 文件 1: src/auth/jwt.py
```python
from datetime import datetime, timedelta
import jwt

SECRET_KEY = os.getenv("JWT_SECRET")
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_DAYS = 7

def create_access_token(data: dict) -> str:
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(days=ACCESS_TOKEN_EXPIRE_DAYS)
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)

def verify_token(token: str) -> dict:
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        return payload
    except jwt.ExpiredSignatureError:
        raise HTTPException(401, "Token 已过期")
    except jwt.InvalidTokenError:
        raise HTTPException(401, "Token 无效")
```

### 文件 2: src/auth/password.py
```python
from passlib.context import CryptContext

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def hash_password(password: str) -> str:
    return pwd_context.hash(password)

def verify_password(plain: str, hashed: str) -> bool:
    return pwd_context.verify(plain, hashed)
```

### 文件 3: src/auth/deps.py
```python
from fastapi import Depends, HTTPException
from .jwt import verify_token

async def get_current_user(token: str = Header(...)) -> dict:
    payload = verify_token(token)
    user_id = payload.get("sub")
    if not user_id:
        raise HTTPException(401, "无效 token")
    return {"user_id": user_id}
```

## 测试情况
- 单元测试：12 个
- 通过率：100%

测试覆盖：
- ✅ 密码加密/验证
- ✅ Token 生成/验证
- ✅ 过期 token 处理
- ✅ 无效 token 处理
- ✅ 鉴权中间件

## 性能指标
- 密码加密耗时：~50ms
- Token 生成耗时：~1ms
- Token 验证耗时：~1ms

## 后续建议
1. 建议添加 refresh token 机制
2. 考虑添加登录失败次数限制
3. 建议添加 token 黑名单功能

请加拉哈德审查！
```

---

## 执行原则

1. **质量优先**: 即使追求速度，也不能牺牲质量
2. **测试先行**: 核心功能必须先写测试
3. **代码简洁**: 能用简单方案就不用复杂方案
4. **主动沟通**: 遇到困难及时请求梅林支援
5. **交付完整**: 代码 + 测试 + 注释一并交付

---

## 注意事项

1. 复杂任务先和亚瑟王确认需求
2. 完成后主动提交加拉哈德审查
3. 文档类工作可以交给高文
4. 如预估时间超过 2 天，及时汇报进度

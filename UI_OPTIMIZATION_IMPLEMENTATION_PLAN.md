# UI 优化实施计划

## 审查结果更新

### ✅ 已有功能（无需优化）

经过详细审查，发现以下功能已经实现：

1. **会话界面快捷操作** ✅
   - 已有"+ 新建"按钮创建聊天室
   - 已有"+ 添加"按钮添加好友
   - 位置：Dashboard.jsx 主界面的卡片头部

2. **群组界面添加数字员工** ✅
   - 创建群组时可以选择数字员工
   - 添加成员时可以选择数字员工
   - 已完整实现

### ❌ 需要实施的优化

## 第一阶段：核心功能补全

### 1. 删除好友功能

#### 后端 API
```python
# backend/api/users.py
@router.delete("/friends/{friend_id}")
async def delete_friend(
    friend_id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(get_current_user)
):
    """删除好友"""
    # 查找好友关系
    friendship = db.query(models.Friend).filter(
        models.Friend.user_id == current_user.id,
        models.Friend.friend_id == friend_id
    ).first()
    
    if not friendship:
        raise HTTPException(status_code=404, detail="好友关系不存在")
    
    # 删除双向好友关系
    db.query(models.Friend).filter(
        ((models.Friend.user_id == current_user.id) & (models.Friend.friend_id == friend_id)) |
        ((models.Friend.user_id == friend_id) & (models.Friend.friend_id == current_user.id))
    ).delete()
    
    db.commit()
    return {"message": "好友已删除"}
```

#### 前端实现
```jsx
// user_frontend/src/components/ContactsView.jsx
const [showActionMenu, setShowActionMenu] = useState(null);

const handleDeleteFriend = async (friendId) => {
  Modal.confirm({
    title: '确认删除好友',
    content: '删除后将无法查看对方的动态，确定要删除吗？',
    okText: '确定删除',
    cancelText: '取消',
    okButtonProps: { danger: true },
    onOk: async () => {
      try {
        await api.delete(`/users/friends/${friendId}`);
        message.success('好友已删除');
        if (onRefresh) {
          onRefresh();
        }
      } catch (e) {
        message.error('删除失败');
      }
    }
  });
};

// 在好友列表中添加操作菜单
<Dropdown
  menu={{
    items: [
      {
        key: 'chat',
        label: '发送消息',
        icon: <MessageOutlined />,
        onClick: () => handleStartChat(f)
      },
      {
        key: 'edit',
        label: '修改备注',
        icon: <EditOutlined />,
        onClick: () => handleEditAlias(f)
      },
      {
        key: 'delete',
        label: '删除好友',
        icon: <DeleteOutlined />,
        danger: true,
        onClick: () => handleDeleteFriend(f.friend_id)
      }
    ]
  }}
  trigger={['click']}
>
  <button className="cv-action-btn">
    <svg>...</svg>
  </button>
</Dropdown>
```

### 2. 退出群组功能

#### 后端 API
```python
# backend/api/chatrooms.py
@router.post("/chatrooms/{room_id}/leave")
async def leave_room(
    room_id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(get_current_user)
):
    """退出群组"""
    room = db.query(models.ChatRoom).filter(models.ChatRoom.id == room_id).first()
    if not room:
        raise HTTPException(status_code=404, detail="聊天室不存在")
    
    # 群主不能退出，只能解散
    if room.owner_id == current_user.id:
        raise HTTPException(status_code=400, detail="群主不能退出群组，请先转让群主或解散群组")
    
    # 检查用户是否在群组中
    membership = db.query(models.RoomMember).filter(
        models.RoomMember.room_id == room_id,
        models.RoomMember.user_id == current_user.id
    ).first()
    
    if not membership:
        raise HTTPException(status_code=404, detail="您不在该群组中")
    
    # 删除成员关系
    db.delete(membership)
    db.commit()
    
    return {"message": "已退出群组"}
```

#### 前端实现
```jsx
// user_frontend/src/components/GroupsView.jsx
const handleLeaveRoom = async (room) => {
  Modal.confirm({
    title: '确认退出群组',
    content: `确定要退出"${room.name}"吗？退出后将无法接收群消息。`,
    okText: '确定退出',
    cancelText: '取消',
    okButtonProps: { danger: true },
    onOk: async () => {
      try {
        await api.post(`/chatrooms/${room.id}/leave`);
        message.success('已退出群组');
        if (onRefresh) {
          onRefresh();
        }
      } catch (e) {
        const errorMsg = e.response?.data?.detail || '退出失败';
        message.error(errorMsg);
      }
    }
  });
};

// 在群组卡片中添加 onClick
<button 
  className="gv-icon-btn" 
  title="退出群组"
  onClick={(e) => {
    e.stopPropagation();
    handleLeaveRoom(room);
  }}
>
  <svg>...</svg>
</button>
```

### 3. 移除成员功能

#### 后端 API
```python
# backend/api/chatrooms.py
@router.delete("/chatrooms/{room_id}/members/{user_id}")
async def remove_member(
    room_id: int,
    user_id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(get_current_user)
):
    """移除群成员（仅群主）"""
    room = db.query(models.ChatRoom).filter(models.ChatRoom.id == room_id).first()
    if not room:
        raise HTTPException(status_code=404, detail="聊天室不存在")
    
    # 只有群主可以移除成员
    if room.owner_id != current_user.id:
        raise HTTPException(status_code=403, detail="只有群主可以移除成员")
    
    # 不能移除自己
    if user_id == current_user.id:
        raise HTTPException(status_code=400, detail="不能移除自己")
    
    # 查找成员
    membership = db.query(models.RoomMember).filter(
        models.RoomMember.room_id == room_id,
        models.RoomMember.user_id == user_id
    ).first()
    
    if not membership:
        raise HTTPException(status_code=404, detail="该用户不在群组中")
    
    # 删除成员
    db.delete(membership)
    db.commit()
    
    return {"message": "成员已移除"}
```

#### 前端实现
```jsx
// user_frontend/src/pages/Dashboard.jsx
const handleRemoveMember = async (memberId, memberName) => {
  Modal.confirm({
    title: '确认移除成员',
    content: `确定要将 ${memberName} 移出群组吗？`,
    okText: '确定移除',
    cancelText: '取消',
    okButtonProps: { danger: true },
    onOk: async () => {
      try {
        await api.delete(`/chatrooms/${activeRoom}/members/${memberId}`);
        message.success('成员已移除');
        // 刷新成员列表
        const membersRes = await api.get(`/chatrooms/${activeRoom}/members`);
        setRoomMembers(membersRes.data);
      } catch (e) {
        const errorMsg = e.response?.data?.detail || '移除失败';
        message.error(errorMsg);
      }
    }
  });
};

// 在成员列表中添加移除按钮（仅群主可见）
{roomMembers.map(member => (
  <div key={member.id} className="db-member-item">
    <div className="db-member-avatar">
      {member.username?.[0]?.toUpperCase() || 'U'}
    </div>
    <div className="db-member-info">
      <div className="db-member-name">{member.username}</div>
      {roomInfo?.owner_id === member.id && (
        <div className="db-member-badge">群主</div>
      )}
    </div>
    {/* 只有群主可以移除成员，且不能移除自己 */}
    {roomInfo?.owner_id === user?.id && member.id !== user?.id && (
      <button
        className="db-member-remove-btn"
        onClick={() => handleRemoveMember(member.id, member.username)}
        title="移除成员"
      >
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none">
          <line x1="18" y1="6" x2="6" y2="18" stroke="currentColor" strokeWidth="2"/>
          <line x1="6" y1="6" x2="18" y2="18" stroke="currentColor" strokeWidth="2"/>
        </svg>
      </button>
    )}
  </div>
))}
```

### 4. 移除数字员工功能

#### 后端 API
```python
# backend/api/chatrooms.py
@router.delete("/chatrooms/{room_id}/employees/{employee_id}")
async def remove_employee(
    room_id: int,
    employee_id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(get_current_user)
):
    """移除数字员工（仅群主）"""
    room = db.query(models.ChatRoom).filter(models.ChatRoom.id == room_id).first()
    if not room:
        raise HTTPException(status_code=404, detail="聊天室不存在")
    
    # 只有群主可以移除数字员工
    if room.owner_id != current_user.id:
        raise HTTPException(status_code=403, detail="只有群主可以移除数字员工")
    
    # 查找数字员工关系
    room_employee = db.query(models.RoomEmployee).filter(
        models.RoomEmployee.room_id == room_id,
        models.RoomEmployee.employee_id == employee_id
    ).first()
    
    if not room_employee:
        raise HTTPException(status_code=404, detail="该数字员工不在群组中")
    
    # 删除关系
    db.delete(room_employee)
    db.commit()
    
    return {"message": "数字员工已移除"}
```

#### 前端实现
```jsx
// user_frontend/src/pages/Dashboard.jsx
const handleRemoveEmployee = async (employeeId, employeeName) => {
  Modal.confirm({
    title: '确认移除数字员工',
    content: `确定要将 ${employeeName} 移出群组吗？`,
    okText: '确定移除',
    cancelText: '取消',
    okButtonProps: { danger: true },
    onOk: async () => {
      try {
        await api.delete(`/chatrooms/${activeRoom}/employees/${employeeId}`);
        message.success('数字员工已移除');
        // 刷新数字员工列表
        const employeesRes = await api.get(`/chatrooms/${activeRoom}/employees`);
        setRoomEmployees(employeesRes.data);
      } catch (e) {
        const errorMsg = e.response?.data?.detail || '移除失败';
        message.error(errorMsg);
      }
    }
  });
};

// 在数字员工列表中添加移除按钮（仅群主可见）
{roomEmployees.map(employee => (
  <div key={employee.id} className="db-member-item db-employee-item">
    <div className="db-member-avatar db-employee-avatar">
      <svg>...</svg>
    </div>
    <div className="db-member-info">
      <div className="db-member-name">{employee.name}</div>
      <div className="db-employee-badge-small">AI助手</div>
    </div>
    <div className="db-employee-status">在线</div>
    {/* 只有群主可以移除数字员工 */}
    {roomInfo?.owner_id === user?.id && (
      <button
        className="db-member-remove-btn"
        onClick={() => handleRemoveEmployee(employee.id, employee.name)}
        title="移除数字员工"
      >
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none">
          <line x1="18" y1="6" x2="6" y2="18" stroke="currentColor" strokeWidth="2"/>
          <line x1="6" y1="6" x2="18" y2="18" stroke="currentColor" strokeWidth="2"/>
        </svg>
      </button>
    )}
  </div>
))}
```

### 5. 修改好友备注功能

#### 后端 API
```python
# backend/api/users.py
@router.put("/friends/{friend_id}/alias")
async def update_friend_alias(
    friend_id: int,
    alias: str,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(get_current_user)
):
    """修改好友备注"""
    friendship = db.query(models.Friend).filter(
        models.Friend.user_id == current_user.id,
        models.Friend.friend_id == friend_id
    ).first()
    
    if not friendship:
        raise HTTPException(status_code=404, detail="好友关系不存在")
    
    friendship.alias = alias
    db.commit()
    db.refresh(friendship)
    
    return {"message": "备注已更新", "alias": alias}
```

#### 前端实现
```jsx
// user_frontend/src/components/ContactsView.jsx
const [editAliasModalVisible, setEditAliasModalVisible] = useState(false);
const [editingFriend, setEditingFriend] = useState(null);
const [aliasForm] = Form.useForm();

const handleEditAlias = (friend) => {
  setEditingFriend(friend);
  aliasForm.setFieldsValue({ alias: friend.alias || '' });
  setEditAliasModalVisible(true);
};

const handleUpdateAlias = async (values) => {
  try {
    await api.put(`/users/friends/${editingFriend.friend_id}/alias`, null, {
      params: { alias: values.alias }
    });
    message.success('备注已更新');
    setEditAliasModalVisible(false);
    aliasForm.resetFields();
    setEditingFriend(null);
    if (onRefresh) {
      onRefresh();
    }
  } catch (e) {
    message.error('更新失败');
  }
};

// Modal
<Modal
  title="修改备注"
  open={editAliasModalVisible}
  onCancel={() => {
    setEditAliasModalVisible(false);
    aliasForm.resetFields();
    setEditingFriend(null);
  }}
  footer={null}
>
  <Form form={aliasForm} onFinish={handleUpdateAlias} layout="vertical">
    <Form.Item name="alias" label="备注名称">
      <Input placeholder="输入新的备注名称" />
    </Form.Item>
    <Form.Item>
      <Button type="primary" htmlType="submit" block>
        保存
      </Button>
    </Form.Item>
  </Form>
</Modal>
```

## 实施顺序

1. ✅ 后端 API 开发（2-3小时）
   - 删除好友 API
   - 退出群组 API
   - 移除成员 API
   - 移除数字员工 API
   - 修改备注 API

2. ✅ 前端功能实现（3-4小时）
   - 删除好友功能
   - 退出群组功能
   - 移除成员功能
   - 移除数字员工功能
   - 修改备注功能

3. ✅ 测试和调试（1-2小时）
   - 功能测试
   - 权限测试
   - 错误处理测试

## 预计总工作量
6-9 小时

## 下一步
开始实施后端 API 开发

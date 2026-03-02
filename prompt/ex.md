Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5130b074] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1247600835 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==> Parameters: testuser(String), 0(Integer)
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5130b074]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@74bd2dcc] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@551190591 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE id=? AND del_flag=0
==> Parameters: 5(Long)
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:00:25, 0
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@74bd2dcc]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@4975d95c] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1413172979 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: UPDATE schedule SET title=?, content=?, location=?, reminder=?, user_id=?, update_time=? WHERE id=? AND del_flag=0
==> Parameters: 测试拖拽日程(String), (String), (String), 0(Integer), 1(Long), 2026-02-09T14:01:05.404161600(LocalDateTime), 5(Long)
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@4975d95c]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@446d30f0] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@590724632 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==> Parameters: 1(Long), 4(Integer), 日程管理(String), 日程管理修改(String), PUT(String), /api/front/schedule(String), [UpDataScheduleDTO(id=5, title=测试拖拽日程, content=, scheduleDate=null, startTime=13:54, endTime=13:54:02, location=, reminder=0)](String), 192.168.2.11(String), 1(Integer), 11(Long), 2026-02-09T14:01:05.412947900(LocalDateTime), 2026-02-09T14:01:05.412947900(LocalDateTime)
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@446d30f0]
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5b27bbfd] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5344ab0f] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@55c2cbae] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1a6efe12] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1acae205] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@678106416 wrapping com.mysql.cj.jdbc.ConnectionImpl@77ccd9bc] will not be managed by Spring
JDBC Connection [HikariProxyConnection@72753707 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
JDBC Connection [HikariProxyConnection@1986794887 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
JDBC Connection [HikariProxyConnection@505080001 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==> Parameters: testuser(String), 0(Integer)
==> Parameters: testuser(String), 0(Integer)
==> Parameters: testuser(String), 0(Integer)
==> Parameters: testuser(String), 0(Integer)
JDBC Connection [HikariProxyConnection@1748322184 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
Creating a new SqlSession
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5acbfa15] was not registered for synchronization because synchronization is not active
==> Parameters: testuser(String), 0(Integer)
JDBC Connection [HikariProxyConnection@81545393 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
==> Parameters: testuser(String), 0(Integer)
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==      Total: 1
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1a6efe12]
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==      Total: 1
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1acae205]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5344ab0f]
<==      Total: 1
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@55c2cbae]
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5b27bbfd]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5acbfa15]
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3e5bec41] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5c83796a] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@8ae2942] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
JDBC Connection [HikariProxyConnection@719961382 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
Creating a new SqlSession
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
JDBC Connection [HikariProxyConnection@1395137526 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@64a5beb4] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1265765442 wrapping com.mysql.cj.jdbc.ConnectionImpl@77ccd9bc] will not be managed by Spring
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@523bc55a] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
==> Parameters: 1(Long), 0(Integer)
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@531aa35e] was not registered for synchronization because synchronization is not active
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
==> Parameters: 1(Long), 0(Integer)
JDBC Connection [HikariProxyConnection@699577071 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
JDBC Connection [HikariProxyConnection@883258547 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
JDBC Connection [HikariProxyConnection@1443160186 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
==> Parameters: 1(Long), 0(Integer)
==> Parameters: 1(Long), 0(Integer)
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==      Total: 2
<==      Total: 2
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5c83796a]
<==      Total: 2
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
Creating a new SqlSession
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3e5bec41]
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@4216555f] was not registered for synchronization because synchronization is not active
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@8ae2942]
Creating a new SqlSession
<==      Total: 2
<==      Total: 2
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@2be87ca4] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1724e42c] was not registered for synchronization because synchronization is not active
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@523bc55a]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@64a5beb4]
Creating a new SqlSession
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@54fb8203] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@85535838 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@7b201bb1] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1244705916 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
<==      Total: 2
JDBC Connection [HikariProxyConnection@1857629107 wrapping com.mysql.cj.jdbc.ConnectionImpl@77ccd9bc] will not be managed by Spring
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@531aa35e]
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
JDBC Connection [HikariProxyConnection@851008127 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
Creating a new SqlSession
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-05](String), 192.168.2.11(String), 1(Integer), 3(Long), 2026-02-09T14:01:05.447453400(LocalDateTime), 2026-02-09T14:01:05.447453400(LocalDateTime)
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@ed4c8a0] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1491504339 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-03](String), 192.168.2.11(String), 1(Integer), 5(Long), 2026-02-09T14:01:05.449074100(LocalDateTime), 2026-02-09T14:01:05.449074100(LocalDateTime)
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-01](String), 192.168.2.11(String), 1(Integer), 3(Long), 2026-02-09T14:01:05.447453400(LocalDateTime), 2026-02-09T14:01:05.447453400(LocalDateTime)
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-04](String), 192.168.2.11(String), 1(Integer), 3(Long), 2026-02-09T14:01:05.447453400(LocalDateTime), 2026-02-09T14:01:05.447453400(LocalDateTime)
JDBC Connection [HikariProxyConnection@139627127 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-02](String), 192.168.2.11(String), 1(Integer), 5(Long), 2026-02-09T14:01:05.449074100(LocalDateTime), 2026-02-09T14:01:05.449074100(LocalDateTime)
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-06](String), 192.168.2.11(String), 1(Integer), 4(Long), 2026-02-09T14:01:05.449074100(LocalDateTime), 2026-02-09T14:01:05.449074100(LocalDateTime)
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@7b201bb1]
<==    Updates: 1
<==    Updates: 1
<==    Updates: 1
<==    Updates: 1
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@54fb8203]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1724e42c]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@4216555f]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@ed4c8a0]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@2be87ca4]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@ed4f9b8] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1804246527 wrapping com.mysql.cj.jdbc.ConnectionImpl@77ccd9bc] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==> Parameters: testuser(String), 0(Integer)
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@ed4f9b8]
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@79a28a2] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@25b50a4f] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@470059d5] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@6d2a007c] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@156336951 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
JDBC Connection [HikariProxyConnection@1156762254 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
JDBC Connection [HikariProxyConnection@149096599 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
Creating a new SqlSession
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@4279674a] was not registered for synchronization because synchronization is not active
==> Parameters: testuser(String), 0(Integer)
JDBC Connection [HikariProxyConnection@356046084 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
==> Parameters: testuser(String), 0(Integer)
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==> Parameters: testuser(String), 0(Integer)
==> Parameters: testuser(String), 0(Integer)
JDBC Connection [HikariProxyConnection@1808355204 wrapping com.mysql.cj.jdbc.ConnectionImpl@77ccd9bc] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==      Total: 1
<==      Total: 1
<==      Total: 1
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@6d2a007c]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@470059d5]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@79a28a2]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@25b50a4f]
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@31c9dd7] was not registered for synchronization because synchronization is not active
<==      Total: 2
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@4279674a]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@10995d97] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1279281820 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
JDBC Connection [HikariProxyConnection@424885241 wrapping com.mysql.cj.jdbc.ConnectionImpl@77ccd9bc] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==> Parameters: testuser(String), 0(Integer)
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-07](String), 192.168.2.11(String), 1(Integer), 2(Long), 2026-02-09T14:01:05.472582700(LocalDateTime), 2026-02-09T14:01:05.472582700(LocalDateTime)
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@27b71aa2] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5c91d39e] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@6bb64b0b] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@242077dc] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@169357206 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
JDBC Connection [HikariProxyConnection@1648107888 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
JDBC Connection [HikariProxyConnection@692774501 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
JDBC Connection [HikariProxyConnection@1445105633 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
<==      Total: 1
==> Parameters: 1(Long), 0(Integer)
==> Parameters: 1(Long), 0(Integer)
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@31c9dd7]
==> Parameters: 1(Long), 0(Integer)
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==      Total: 2
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==      Total: 2
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@27b71aa2]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5c91d39e]
<==      Total: 2
Creating a new SqlSession
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1055c35d] was not registered for synchronization because synchronization is not active
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@242077dc]
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@16816e62] was not registered for synchronization because synchronization is not active
<==      Total: 2
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@30831a71] was not registered for synchronization because synchronization is not active
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@6bb64b0b]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@428e5411] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
JDBC Connection [HikariProxyConnection@1155420687 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
JDBC Connection [HikariProxyConnection@262715903 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
JDBC Connection [HikariProxyConnection@389678378 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@173771f7] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@465150296 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-09](String), 192.168.2.11(String), 1(Integer), 1(Long), 2026-02-09T14:01:05.475905600(LocalDateTime), 2026-02-09T14:01:05.475905600(LocalDateTime)
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-08](String), 192.168.2.11(String), 1(Integer), 1(Long), 2026-02-09T14:01:05.475905600(LocalDateTime), 2026-02-09T14:01:05.475905600(LocalDateTime)
JDBC Connection [HikariProxyConnection@1889711331 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-11](String), 192.168.2.11(String), 1(Integer), 1(Long), 2026-02-09T14:01:05.475905600(LocalDateTime), 2026-02-09T14:01:05.475905600(LocalDateTime)
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-10](String), 192.168.2.11(String), 1(Integer), 1(Long), 2026-02-09T14:01:05.475905600(LocalDateTime), 2026-02-09T14:01:05.475905600(LocalDateTime)
==> Parameters: 1(Long), 0(Integer)
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==      Total: 2
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@173771f7]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@288da21] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@773634894 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
<==    Updates: 1
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@10995d97]
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-12](String), 192.168.2.11(String), 1(Integer), 2(Long), 2026-02-09T14:01:05.477691800(LocalDateTime), 2026-02-09T14:01:05.477691800(LocalDateTime)
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@30831a71]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3c1576ce] was not registered for synchronization because synchronization is not active
<==    Updates: 1
<==    Updates: 1
<==    Updates: 1
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@428e5411]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@16816e62]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@288da21]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1055c35d]
JDBC Connection [HikariProxyConnection@545804809 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==> Parameters: testuser(String), 0(Integer)
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3c1576ce]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@9a1783f] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@504745155 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3caaf22c] was not registered for synchronization because synchronization is not active
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==      Total: 2
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@9a1783f]
JDBC Connection [HikariProxyConnection@459911865 wrapping com.mysql.cj.jdbc.ConnectionImpl@77ccd9bc] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@c37a57b] was not registered for synchronization because synchronization is not active
==> Parameters: testuser(String), 0(Integer)
JDBC Connection [HikariProxyConnection@248857666 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-13](String), 192.168.2.11(String), 1(Integer), 4(Long), 2026-02-09T14:01:05.492127200(LocalDateTime), 2026-02-09T14:01:05.492127200(LocalDateTime)
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3caaf22c]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@48162aa4] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@600218136 wrapping com.mysql.cj.jdbc.ConnectionImpl@77ccd9bc] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3421bb86] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@6fdaaceb] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@2c26118e] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@17cd9a83] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1489840581 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
JDBC Connection [HikariProxyConnection@602740370 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
==> Parameters: testuser(String), 0(Integer)
==> Parameters: testuser(String), 0(Integer)
JDBC Connection [HikariProxyConnection@1352261125 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
==> Parameters: testuser(String), 0(Integer)
<==      Total: 2
JDBC Connection [HikariProxyConnection@296851626 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@48162aa4]
<==    Updates: 1
Creating a new SqlSession
==> Parameters: testuser(String), 0(Integer)
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3d8ae0d2] was not registered for synchronization because synchronization is not active
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@c37a57b]
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==      Total: 1
<==      Total: 1
JDBC Connection [HikariProxyConnection@1152433869 wrapping com.mysql.cj.jdbc.ConnectionImpl@77ccd9bc] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@17cd9a83]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@6fdaaceb]
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3421bb86]
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-14](String), 192.168.2.11(String), 1(Integer), 3(Long), 2026-02-09T14:01:05.498706500(LocalDateTime), 2026-02-09T14:01:05.498706500(LocalDateTime)
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@2c26118e]
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@41ffd68d] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1e45f6b4] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@7ee02dc9] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@720ac9b8] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@616737891 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
JDBC Connection [HikariProxyConnection@30837396 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
JDBC Connection [HikariProxyConnection@983389619 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
JDBC Connection [HikariProxyConnection@1193559064 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
==> Parameters: 1(Long), 0(Integer)
==> Parameters: 1(Long), 0(Integer)
==> Parameters: 1(Long), 0(Integer)
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==      Total: 2
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==      Total: 2
<==      Total: 2
<==      Total: 2
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@41ffd68d]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@720ac9b8]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@7ee02dc9]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1e45f6b4]
Creating a new SqlSession
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@6fd55784] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@2b84e0f1] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@2c20ee8a] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5649599] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@258456368 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
JDBC Connection [HikariProxyConnection@2048224921 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
JDBC Connection [HikariProxyConnection@492920300 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
JDBC Connection [HikariProxyConnection@1352777549 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
<==    Updates: 1
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-16](String), 192.168.2.11(String), 1(Integer), 2(Long), 2026-02-09T14:01:05.503552500(LocalDateTime), 2026-02-09T14:01:05.503552500(LocalDateTime)
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-15](String), 192.168.2.11(String), 1(Integer), 2(Long), 2026-02-09T14:01:05.503552500(LocalDateTime), 2026-02-09T14:01:05.503552500(LocalDateTime)
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-17](String), 192.168.2.11(String), 1(Integer), 2(Long), 2026-02-09T14:01:05.503552500(LocalDateTime), 2026-02-09T14:01:05.503552500(LocalDateTime)
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-18](String), 192.168.2.11(String), 1(Integer), 2(Long), 2026-02-09T14:01:05.503552500(LocalDateTime), 2026-02-09T14:01:05.503552500(LocalDateTime)
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3d8ae0d2]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@435c2da1] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@158405492 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==> Parameters: testuser(String), 0(Integer)
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@435c2da1]
<==    Updates: 1
Creating a new SqlSession
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@2c20ee8a]
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@737fda4d] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1366081702 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
<==    Updates: 1
<==    Updates: 1
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@2b84e0f1]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@6fd55784]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5649599]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@7141c128] was not registered for synchronization because synchronization is not active
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
JDBC Connection [HikariProxyConnection@986501765 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
==> Parameters: testuser(String), 0(Integer)
<==      Total: 2
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@737fda4d]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@523a0d] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@225584632 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==      Total: 1
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-19](String), 192.168.2.11(String), 1(Integer), 2(Long), 2026-02-09T14:01:05.511542100(LocalDateTime), 2026-02-09T14:01:05.511542100(LocalDateTime)
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@7141c128]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@46cde111] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@964309089 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==    Updates: 1
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@523a0d]
<==      Total: 2
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@46cde111]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5ce2f4df] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1972257595 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-20](String), 192.168.2.11(String), 1(Integer), 3(Long), 2026-02-09T14:01:05.517902500(LocalDateTime), 2026-02-09T14:01:05.517902500(LocalDateTime)
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@63d5bc5d] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@892367390 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==> Parameters: testuser(String), 0(Integer)
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3780877e] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@d3e4996] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@2c6b2daf] was not registered for synchronization because synchronization is not active
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
JDBC Connection [HikariProxyConnection@703462183 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
JDBC Connection [HikariProxyConnection@1835837497 wrapping com.mysql.cj.jdbc.ConnectionImpl@77ccd9bc] will not be managed by Spring
JDBC Connection [HikariProxyConnection@33088939 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
<==      Total: 1
==> Parameters: testuser(String), 0(Integer)
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@63d5bc5d]
==> Parameters: testuser(String), 0(Integer)
==> Parameters: testuser(String), 0(Integer)
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==    Updates: 1
<==      Total: 1
<==      Total: 1
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3780877e]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5ce2f4df]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@2c6b2daf]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@d3e4996]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@56db4bc3] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
JDBC Connection [HikariProxyConnection@413278737 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@6b0dccc3] was not registered for synchronization because synchronization is not active
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
Creating a new SqlSession
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@514b39f9] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5a8a63e] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@2090099315 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@193a1ae0] was not registered for synchronization because synchronization is not active
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==> Parameters: testuser(String), 0(Integer)
JDBC Connection [HikariProxyConnection@1657008089 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
JDBC Connection [HikariProxyConnection@2057645540 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
JDBC Connection [HikariProxyConnection@1825135165 wrapping com.mysql.cj.jdbc.ConnectionImpl@77ccd9bc] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
==> Parameters: 1(Long), 0(Integer)
==> Parameters: 1(Long), 0(Integer)
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==      Total: 2
<==      Total: 1
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@56db4bc3]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@6b0dccc3]
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==      Total: 2
<==      Total: 2
<==      Total: 2
Creating a new SqlSession
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@193a1ae0]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@514b39f9]
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@229626] was not registered for synchronization because synchronization is not active
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5e326cd1] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1960531c] was not registered for synchronization because synchronization is not active
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5a8a63e]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@2f128a5f] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@292300088 wrapping com.mysql.cj.jdbc.ConnectionImpl@27a68217] will not be managed by Spring
JDBC Connection [HikariProxyConnection@204161202 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
JDBC Connection [HikariProxyConnection@1875591381 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
JDBC Connection [HikariProxyConnection@395739373 wrapping com.mysql.cj.jdbc.ConnectionImpl@77ccd9bc] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-23](String), 192.168.2.11(String), 1(Integer), 1(Long), 2026-02-09T14:01:05.526757100(LocalDateTime), 2026-02-09T14:01:05.526757100(LocalDateTime)
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-22](String), 192.168.2.11(String), 1(Integer), 1(Long), 2026-02-09T14:01:05.526757100(LocalDateTime), 2026-02-09T14:01:05.526757100(LocalDateTime)
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-24](String), 192.168.2.11(String), 1(Integer), 1(Long), 2026-02-09T14:01:05.526757100(LocalDateTime), 2026-02-09T14:01:05.526757100(LocalDateTime)
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-21](String), 192.168.2.11(String), 1(Integer), 2(Long), 2026-02-09T14:01:05.526757100(LocalDateTime), 2026-02-09T14:01:05.526757100(LocalDateTime)
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@371d8fdc] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1788548517 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==> Parameters: testuser(String), 0(Integer)
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@bcb5b59] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@237364535 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
==> Parameters: 1(Long), 0(Integer)
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@371d8fdc]
<==    Updates: 1
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5e326cd1]
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==      Total: 2
<==    Updates: 1
<==    Updates: 1
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@2f128a5f]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@bcb5b59]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@229626]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1960531c]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@76599b4b] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@655951690 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1e25e91d] was not registered for synchronization because synchronization is not active
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-25](String), 192.168.2.11(String), 1(Integer), 3(Long), 2026-02-09T14:01:05.533892700(LocalDateTime), 2026-02-09T14:01:05.533892700(LocalDateTime)
JDBC Connection [HikariProxyConnection@1159591530 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==      Total: 2
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1e25e91d]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1c26cfe3] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@771399803 wrapping com.mysql.cj.jdbc.ConnectionImpl@9541664] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-26](String), 192.168.2.11(String), 1(Integer), 2(Long), 2026-02-09T14:01:05.536390600(LocalDateTime), 2026-02-09T14:01:05.536390600(LocalDateTime)
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@76599b4b]
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@1c26cfe3]
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@7eba05a1] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5333aacc] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1639916961 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
JDBC Connection [HikariProxyConnection@789237065 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==> Parameters: testuser(String), 0(Integer)
==> Parameters: testuser(String), 0(Integer)
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==      Total: 1
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@5333aacc]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@7eba05a1]
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@54001123] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@669250e6] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@674882354 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
JDBC Connection [HikariProxyConnection@2050593039 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==>  Preparing: SELECT id,title,content,start_time,end_time,location,reminder,user_id,create_time,update_time,del_flag FROM schedule WHERE del_flag=0 AND (user_id = ? AND del_flag = ?) ORDER BY start_time ASC
==> Parameters: 1(Long), 0(Integer)
==> Parameters: 1(Long), 0(Integer)
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==    Columns: id, title, content, start_time, end_time, location, reminder, user_id, create_time, update_time, del_flag
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 4, 日程和任务的区别是什么, <<BLOB>>, 2026-01-26 03:04:16, 2026-01-28 16:00:00, , 0, 1, 2026-01-26 11:04:19, 2026-02-09 13:59:30, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==        Row: 5, 测试拖拽日程, <<BLOB>>, 2026-02-09 13:54:27, 2026-02-14 13:54:29, , 0, 1, 2026-02-09 13:54:34, 2026-02-09 14:01:05, 0
<==      Total: 2
<==      Total: 2
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@669250e6]
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@54001123]
Creating a new SqlSession
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@58da9691] was not registered for synchronization because synchronization is not active
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@73651189] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@658022351 wrapping com.mysql.cj.jdbc.ConnectionImpl@64993ad5] will not be managed by Spring
JDBC Connection [HikariProxyConnection@750512140 wrapping com.mysql.cj.jdbc.ConnectionImpl@5628ea4] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-27](String), 192.168.2.11(String), 1(Integer), 1(Long), 2026-02-09T14:01:05.549841600(LocalDateTime), 2026-02-09T14:01:05.549841600(LocalDateTime)
==> Parameters: 1(Long), 6(Integer), 日程管理(String), 日程管理查询(String), GET(String), /api/front/schedule/date(String), [2026-02-28](String), 192.168.2.11(String), 1(Integer), 1(Long), 2026-02-09T14:01:05.549841600(LocalDateTime), 2026-02-09T14:01:05.549841600(LocalDateTime)
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@58da9691]
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@73651189]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@474e9e6e] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@1527721626 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: SELECT id,username,password,real_name,email,phone,avatar,status,create_time,update_time,del_flag FROM sys_user WHERE del_flag=0 AND (username = ? AND del_flag = ?)
==> Parameters: testuser(String), 0(Integer)
<==    Columns: id, username, password, real_name, email, phone, avatar, status, create_time, update_time, del_flag
<==        Row: 1, testuser, $2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q, 再次更新后的名字, newemail@example.com, 13412514545, null, 1, 2026-01-15 10:26:22, 2026-01-21 09:53:36, 0
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@474e9e6e]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3852a2ba] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@199026224 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: SELECT COUNT( * ) AS total FROM notification WHERE del_flag=0 AND (user_id = ? AND del_flag = ? AND is_read = ?)
==> Parameters: 1(Long), 0(Integer), 0(Integer)
<==    Columns: total
<==        Row: 1
<==      Total: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@3852a2ba]
Creating a new SqlSession
SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@b51ed35] was not registered for synchronization because synchronization is not active
JDBC Connection [HikariProxyConnection@641452439 wrapping com.mysql.cj.jdbc.ConnectionImpl@5c640ed4] will not be managed by Spring
==>  Preparing: INSERT INTO operation_log ( user_id, operation_type, operation_module, operation_content, request_method, request_url, request_params, client_ip, operation_result, duration,create_time, update_time ) VALUES ( ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?, ? )
==> Parameters: 1(Long), 6(Integer), 系统(String), 系统查询(String), GET(String), /api/front/notifications/unread-count(String), (String), 192.168.2.11(String), 1(Integer), 2(Long), 2026-02-09T14:01:19.149197700(LocalDateTime), 2026-02-09T14:01:19.149197700(LocalDateTime)
<==    Updates: 1
Closing non transactional SqlSession [org.apache.ibatis.session.defaults.DefaultSqlSession@b51ed35]

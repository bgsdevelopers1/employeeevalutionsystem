-- Cloudflare D1 (SQLite) Schema & Seed Data for EPES

CREATE TABLE IF NOT EXISTS department_list (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  department TEXT NOT NULL,
  description TEXT NOT NULL
);

INSERT OR IGNORE INTO department_list (id, department, description) VALUES
(1, 'IT Department', 'Information Technology Department'),
(2, 'Sample  Departement', 'Sample Only');

CREATE TABLE IF NOT EXISTS designation_list (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  designation TEXT NOT NULL,
  description TEXT NOT NULL
);

INSERT OR IGNORE INTO designation_list (id, designation, description) VALUES
(1, 'Sr. Programmer', 'Senior Programmer'),
(2, 'Jr. Programmer', 'Junior Programmer'),
(3, 'Project Manager', 'Project Manager'),
(4, 'QA/QC Analyst', 'Quality Assurance and Quality Control Analyst');

CREATE TABLE IF NOT EXISTS employee_list (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  employee_id TEXT NOT NULL DEFAULT '',
  firstname TEXT NOT NULL,
  middlename TEXT NOT NULL DEFAULT '',
  lastname TEXT NOT NULL,
  email TEXT NOT NULL,
  password TEXT NOT NULL,
  department_id INTEGER NOT NULL,
  designation_id INTEGER NOT NULL,
  evaluator_id INTEGER NOT NULL,
  avatar TEXT DEFAULT NULL,
  date_created TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT OR IGNORE INTO employee_list (id, employee_id, firstname, middlename, lastname, email, password, department_id, designation_id, evaluator_id, avatar, date_created) VALUES
(1, '', 'John', '', 'Smith', 'jsmith@sample.com', '1254737c076cf867dc53d60a0364f38e', 1, 2, 1, '1607134500_avatar.jpg', '2020-12-05 10:15:38'),
(2, '', 'asdasd', 'd', 'asdasd', 'mwilliams@sample.com', 'a88df23ac492e6e2782df6586a0c645f', 1, 2, 1, 'no-image-available.png', '2021-03-02 13:52:48');

CREATE TABLE IF NOT EXISTS evaluator_list (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  employee_id TEXT NOT NULL DEFAULT '',
  firstname TEXT NOT NULL,
  middlename TEXT NOT NULL DEFAULT '',
  lastname TEXT NOT NULL,
  email TEXT NOT NULL,
  password TEXT NOT NULL,
  avatar TEXT DEFAULT NULL,
  date_created TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT OR IGNORE INTO evaluator_list (id, employee_id, firstname, middlename, lastname, email, password, avatar, date_created) VALUES
(1, '', 'Claire', '', 'Blake', 'cblake@sample.com', '4744ddea876b11dcb1d169fadf494418', '1607136060_47446233-clean-noir-et-gradient-sombre-image-de-fond-abstrait-.jpg', '2020-12-05 10:41:34');

CREATE TABLE IF NOT EXISTS ratings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  employee_id INTEGER NOT NULL,
  task_id INTEGER NOT NULL,
  evaluator_id INTEGER NOT NULL,
  efficiency INTEGER NOT NULL,
  timeliness INTEGER NOT NULL,
  quality INTEGER NOT NULL,
  accuracy INTEGER NOT NULL,
  remarks TEXT NOT NULL,
  date_created TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT OR IGNORE INTO ratings (id, employee_id, task_id, evaluator_id, efficiency, timeliness, quality, accuracy, remarks, date_created) VALUES
(2, 1, 1, 1, 5, 4, 5, 5, 'Sample', '2020-12-05 15:18:40');

CREATE TABLE IF NOT EXISTS system_settings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  contact TEXT NOT NULL,
  address TEXT NOT NULL,
  cover_img TEXT DEFAULT NULL
);

INSERT OR IGNORE INTO system_settings (id, name, email, contact, address, cover_img) VALUES
(1, 'Employee Performance Evaluation System', 'info@sample.comm', '+6948 8542 623', '2102  Caldwell Road, Rochester, New York, 14608', '');

CREATE TABLE IF NOT EXISTS task_list (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  task TEXT NOT NULL,
  description TEXT NOT NULL,
  employee_id INTEGER NOT NULL,
  due_date TEXT NOT NULL,
  completed TEXT NOT NULL DEFAULT '',
  status INTEGER NOT NULL DEFAULT 0,
  date_created TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT OR IGNORE INTO task_list (id, task, description, employee_id, due_date, completed, status, date_created) VALUES
(1, 'Sample Task 1', 'Sample Only', 1, '2020-12-02', '0000-00-00', 2, '2020-12-05 11:06:15'),
(2, 'Sample Task 2', '&lt;span style=&quot;color: rgb(0, 0, 0); font-family: &amp;quot;Open Sans&amp;quot;, Arial, sans-serif; font-size: 14px; text-align: justify;&quot;&gt;Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed gravida, magna eu sagittis venenatis, lorem tellus mollis tellus, viverra facilisis metus odio vel dui. Sed posuere interdum ultrices. Pellentesque blandit enim in condimentum pretium. Suspendisse id tortor sit amet augue rutrum condimentum. Fusce ac mattis purus, eget vehicula sem. Maecenas sit amet orci id lorem tristique tempor. Nullam iaculis quis velit at dapibus. Nullam scelerisque, metus vitae feugiat aliquam, risus turpis pellentesque justo, vitae varius urna leo vitae nisl. Pellentesque viverra ipsum et diam blandit varius. Suspendisse blandit ex vitae hendrerit volutpat. Nulla fermentum dolor at lorem accumsan, nec lacinia mi pellentesque. Mauris ac augue vel elit lobortis maximus.&lt;/span&gt;', 1, '2020-12-24', '0000-00-00', 0, '2020-12-05 13:09:05');

CREATE TABLE IF NOT EXISTS task_progress (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  task_id INTEGER NOT NULL,
  progress TEXT NOT NULL,
  is_complete INTEGER NOT NULL DEFAULT 0,
  date_created TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT OR IGNORE INTO task_progress (id, task_id, progress, is_complete, date_created) VALUES
(1, 1, '&lt;p&gt;Sample Progress&lt;/p&gt;', 0, '2020-12-05 11:29:48'),
(2, 1, '&lt;p&gt;Sample Progress&lt;/p&gt;', 0, '2020-12-05 11:32:15'),
(3, 1, '&lt;p&gt;Sample 2&lt;/p&gt;', 0, '2020-12-05 11:34:18'),
(4, 1, 'asdasd', 0, '2020-12-05 11:34:31'),
(5, 1, '&lt;p&gt;complete&lt;/p&gt;', 1, '2020-12-05 11:54:13');

CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  firstname TEXT NOT NULL,
  lastname TEXT NOT NULL,
  email TEXT NOT NULL,
  password TEXT NOT NULL,
  avatar TEXT DEFAULT NULL,
  date_created TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT OR IGNORE INTO users (id, firstname, lastname, email, password, avatar, date_created) VALUES
(1, 'Administrator', '', 'admin@admin.com', '0192023a7bbd73250516f069df18b500', '1607135820_avatar.jpg', '2020-11-26 10:57:04'),
(2, 'Claire', 'Blake', 'cblake@sample.com', 'cd74fae0a3adf459f73bbf187607ccea', 'no-image-available.png', '2021-03-02 13:53:17');

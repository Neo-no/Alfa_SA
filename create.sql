CREATE TABLE client (
  client_id INT NOT NULL PRIMARY KEY,
  last_name NVARCHAR(200),
  first_name NVARCHAR(200),
  middle_name NVARCHAR(200),
  phone NVARCHAR(50),
  email NVARCHAR(200),
  created_at DATETIME NOT NULL
);

CREATE TABLE branch (
  branch_id INT NOT NULL PRIMARY KEY,
  address NVARCHAR(400) NOT NULL,
  phone NVARCHAR(50),
  work_hours NVARCHAR(200),
  manager_employee_id INT
);

CREATE TABLE employee (
  employee_id INT NOT NULL PRIMARY KEY,
  branch_id INT NOT NULL,
  full_name NVARCHAR(200) NOT NULL,
  work_email NVARCHAR(200),
  work_phone NVARCHAR(50),
  position NVARCHAR(100),
  FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);

ALTER TABLE branch
  ADD FOREIGN KEY (manager_employee_id) REFERENCES employee(employee_id);

CREATE TABLE account (
  account_id INT NOT NULL PRIMARY KEY,
  client_id INT NOT NULL,
  account_number NVARCHAR(40) NOT NULL,
  account_type NVARCHAR(50),
  currency NVARCHAR(10),
  balance DECIMAL(18,2) NOT NULL,
  opened_at DATETIME NOT NULL,
  closed_at DATETIME,
  FOREIGN KEY (client_id) REFERENCES client(client_id)
);

CREATE TABLE app_user (
  user_id INT NOT NULL PRIMARY KEY,
  user_type NVARCHAR(20) NOT NULL,
  client_id INT,
  employee_id INT,
  created_at DATETIME NOT NULL,
  FOREIGN KEY (client_id) REFERENCES client(client_id),
  FOREIGN KEY (employee_id) REFERENCES employee(employee_id)
);

CREATE TABLE order_status (
  order_status_id INT NOT NULL PRIMARY KEY,
  code NVARCHAR(50) NOT NULL,
  name NVARCHAR(100) NOT NULL
);

CREATE TABLE [order] (
  order_id INT NOT NULL PRIMARY KEY,
  client_id INT NOT NULL,
  account_id INT NOT NULL,
  branch_id INT NOT NULL,
  order_status_id INT NOT NULL,
  amount DECIMAL(18,2) NOT NULL,
  commission DECIMAL(18,2) NOT NULL,
  planned_receipt_date DATE,
  actual_issue_date DATE,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  FOREIGN KEY (client_id) REFERENCES client(client_id),
  FOREIGN KEY (account_id) REFERENCES account(account_id),
  FOREIGN KEY (branch_id) REFERENCES branch(branch_id),
  FOREIGN KEY (order_status_id) REFERENCES order_status(order_status_id)
);

CREATE TABLE order_status_history (
  history_id INT NOT NULL PRIMARY KEY,
  order_id INT NOT NULL,
  order_status_id INT NOT NULL,
  changed_at DATETIME NOT NULL,
  changed_by_user_id INT,
  comment NVARCHAR(MAX),
  cancellation_reason NVARCHAR(MAX),
  cancellation_initiator_user_id INT,
  FOREIGN KEY (order_id) REFERENCES [order](order_id),
  FOREIGN KEY (order_status_id) REFERENCES order_status(order_status_id),
  FOREIGN KEY (changed_by_user_id) REFERENCES app_user(user_id),
  FOREIGN KEY (cancellation_initiator_user_id) REFERENCES app_user(user_id)
);

CREATE TABLE transport_request (
  transport_request_id INT NOT NULL PRIMARY KEY,
  order_id INT NOT NULL,
  amount DECIMAL(18,2) NOT NULL,
  planned_delivery_date DATE,
  status NVARCHAR(50),
  created_at DATETIME NOT NULL,
  FOREIGN KEY (order_id) REFERENCES [order](order_id)
);

CREATE TABLE collection_status (
  collection_status_id INT NOT NULL PRIMARY KEY,
  code NVARCHAR(50) NOT NULL,
  name NVARCHAR(100) NOT NULL
);

CREATE TABLE collection (
  collection_id INT NOT NULL PRIMARY KEY,
  transport_request_id INT NOT NULL,
  branch_id INT NOT NULL,
  collection_status_id INT NOT NULL,
  collection_amount DECIMAL(18,2) NOT NULL,
  delivery_date DATE,
  collector NVARCHAR(200),
  confirmed_at DATETIME,
  FOREIGN KEY (transport_request_id) REFERENCES transport_request(transport_request_id),
  FOREIGN KEY (branch_id) REFERENCES branch(branch_id),
  FOREIGN KEY (collection_status_id) REFERENCES collection_status(collection_status_id)
);

CREATE TABLE notification_status (
  notification_status_id INT NOT NULL PRIMARY KEY,
  code NVARCHAR(50) NOT NULL,
  name NVARCHAR(100) NOT NULL
);

CREATE TABLE notification (
  notification_id INT NOT NULL PRIMARY KEY,
  order_id INT,
  recipient_user_id INT NOT NULL,
  notification_status_id INT NOT NULL,
  channel NVARCHAR(50),
  body NVARCHAR(MAX),
  sent_at DATETIME,
  FOREIGN KEY (order_id) REFERENCES [order](order_id),
  FOREIGN KEY (recipient_user_id) REFERENCES app_user(user_id),
  FOREIGN KEY (notification_status_id) REFERENCES notification_status(notification_status_id)
);

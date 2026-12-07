-- ============================================================
-- MySQL 8.4 练习题配套数据
-- 数据库：mysql_practice
-- 字符集：utf8mb4
-- 说明：
--   1) 包含「单表练习」students 表与「电商业务」多表数据；
--   2) orders.total_amount 由 order_items 汇总生成，保证大部分数据一致；
--   3) 为工作级「数据质量巡检」题故意预留了少量异常数据（见文件末尾注释）；
--   4) 分析基准日：2026-12-05。
-- ============================================================

SET NAMES utf8mb4;
DROP DATABASE IF EXISTS mysql_practice;
CREATE DATABASE mysql_practice
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE mysql_practice;

-- ------------------------------------------------------------
-- 1. 单表练习：学生表
-- ------------------------------------------------------------
CREATE TABLE students (
  student_id   INT PRIMARY KEY COMMENT '学号',
  name         VARCHAR(50)  NOT NULL COMMENT '姓名',
  gender       ENUM('男','女') NOT NULL COMMENT '性别',
  age          TINYINT UNSIGNED COMMENT '年龄',
  class_name   VARCHAR(20)  COMMENT '班级',
  major        VARCHAR(50)  COMMENT '专业',
  score        DECIMAL(5,2) COMMENT '成绩',
  enroll_date  DATE         COMMENT '入学日期',
  phone        VARCHAR(20)  COMMENT '手机号',
  city         VARCHAR(30)  COMMENT '城市'
) ENGINE=InnoDB COMMENT='学生表（单表练习）';

-- ------------------------------------------------------------
-- 2. 电商业务表
-- ------------------------------------------------------------
CREATE TABLE customers (
  customer_id   INT PRIMARY KEY,
  name          VARCHAR(50) NOT NULL,
  gender        ENUM('男','女'),
  city          VARCHAR(30),
  register_date DATE,
  vip_level     TINYINT DEFAULT 0 COMMENT '会员等级 0-3'
) ENGINE=InnoDB COMMENT='客户表';

CREATE TABLE categories (
  category_id INT PRIMARY KEY,
  name        VARCHAR(50) NOT NULL,
  parent_id   INT NULL,
  CONSTRAINT fk_categories_parent FOREIGN KEY (parent_id)
    REFERENCES categories(category_id)
) ENGINE=InnoDB COMMENT='商品分类表（自关联）';

CREATE TABLE products (
  product_id  INT PRIMARY KEY,
  name        VARCHAR(100) NOT NULL,
  category_id INT NOT NULL,
  price       DECIMAL(10,2) NOT NULL,
  stock       INT NOT NULL DEFAULT 0,
  status      ENUM('on_sale','off_sale') NOT NULL DEFAULT 'on_sale',
  CONSTRAINT fk_products_category FOREIGN KEY (category_id)
    REFERENCES categories(category_id)
) ENGINE=InnoDB COMMENT='商品表';

CREATE TABLE orders (
  order_id     INT PRIMARY KEY,
  customer_id  INT NOT NULL,
  order_date   DATETIME NOT NULL,
  status       ENUM('pending','paid','shipped','completed','cancelled') NOT NULL,
  total_amount DECIMAL(12,2) NOT NULL,
  channel      ENUM('app','web','mini_program') NOT NULL,
  CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
) ENGINE=InnoDB COMMENT='订单表';

CREATE TABLE order_items (
  item_id    INT PRIMARY KEY,
  order_id   INT NOT NULL,
  product_id INT NOT NULL,
  quantity   INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  discount   DECIMAL(4,2) NOT NULL DEFAULT 0.00 COMMENT '折扣率 0~0.5',
  CONSTRAINT fk_items_order FOREIGN KEY (order_id)
    REFERENCES orders(order_id),
  CONSTRAINT fk_items_product FOREIGN KEY (product_id)
    REFERENCES products(product_id)
) ENGINE=InnoDB COMMENT='订单明细表';

CREATE TABLE payments (
  payment_id INT PRIMARY KEY,
  order_id   INT NOT NULL,
  pay_time   DATETIME NOT NULL,
  method     ENUM('alipay','wechat','card') NOT NULL,
  amount     DECIMAL(12,2) NOT NULL,
  status     ENUM('success','failed') NOT NULL,
  CONSTRAINT fk_payments_order FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
) ENGINE=InnoDB COMMENT='支付流水表';

CREATE TABLE refunds (
  refund_id   INT PRIMARY KEY,
  order_id    INT NOT NULL,
  refund_time DATETIME NOT NULL,
  amount      DECIMAL(12,2) NOT NULL,
  reason      VARCHAR(100),
  CONSTRAINT fk_refunds_order FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
) ENGINE=InnoDB COMMENT='退款单表';

CREATE TABLE refund_items (
  id         INT PRIMARY KEY,
  refund_id  INT NOT NULL,
  product_id INT NOT NULL,
  quantity   INT NOT NULL,
  amount     DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_refund_items_refund FOREIGN KEY (refund_id)
    REFERENCES refunds(refund_id),
  CONSTRAINT fk_refund_items_product FOREIGN KEY (product_id)
    REFERENCES products(product_id)
) ENGINE=InnoDB COMMENT='退款明细表';

CREATE TABLE events (
  event_id    BIGINT PRIMARY KEY,
  customer_id INT NOT NULL,
  event_type  ENUM('view','cart','order','pay') NOT NULL,
  product_id  INT NULL,
  event_time  DATETIME NOT NULL,
  CONSTRAINT fk_events_customer FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
) ENGINE=InnoDB COMMENT='用户行为日志（漏斗分析）';

-- ------------------------------------------------------------
-- 3. 组织与教务表（多表 / 自连接 / 多对多）
-- ------------------------------------------------------------
CREATE TABLE departments (
  dept_id   INT PRIMARY KEY,
  dept_name VARCHAR(50) NOT NULL
) ENGINE=InnoDB COMMENT='部门表';

CREATE TABLE employees (
  emp_id     INT PRIMARY KEY,
  name       VARCHAR(50) NOT NULL,
  dept_id    INT NOT NULL,
  manager_id INT NULL,
  salary     DECIMAL(10,2) NOT NULL,
  hire_date  DATE NOT NULL,
  CONSTRAINT fk_emp_dept FOREIGN KEY (dept_id)
    REFERENCES departments(dept_id),
  CONSTRAINT fk_emp_manager FOREIGN KEY (manager_id)
    REFERENCES employees(emp_id)
) ENGINE=InnoDB COMMENT='员工表（自关联上下级）';

CREATE TABLE teachers (
  teacher_id INT PRIMARY KEY,
  name       VARCHAR(50) NOT NULL,
  title      VARCHAR(20),
  college    VARCHAR(50)
) ENGINE=InnoDB COMMENT='教师表';

CREATE TABLE courses (
  course_id  INT PRIMARY KEY,
  name       VARCHAR(50) NOT NULL,
  credits    TINYINT NOT NULL,
  teacher_id INT NOT NULL,
  CONSTRAINT fk_courses_teacher FOREIGN KEY (teacher_id)
    REFERENCES teachers(teacher_id)
) ENGINE=InnoDB COMMENT='课程表';

CREATE TABLE enrollments (
  student_id INT NOT NULL,
  course_id  INT NOT NULL,
  semester   VARCHAR(20) NOT NULL,
  score      DECIMAL(5,2),
  PRIMARY KEY (student_id, course_id, semester),
  CONSTRAINT fk_enroll_student FOREIGN KEY (student_id)
    REFERENCES students(student_id),
  CONSTRAINT fk_enroll_course FOREIGN KEY (course_id)
    REFERENCES courses(course_id)
) ENGINE=InnoDB COMMENT='选课表（多对多中间表）';

-- ---------------- 学生数据 ----------------

INSERT INTO students (student_id, name, gender, age, class_name, major, score, enroll_date, phone, city) VALUES
(1001, '张伟', '男', 20, '数据科学2301', '数据科学与大数据技术', 92.5, '2023-09-01', '13800001001', '杭州'),
(1002, '王芳', '女', 19, '数据科学2301', '数据科学与大数据技术', 88.0, '2023-09-01', '13800001002', '宁波'),
(1003, '李娜', '女', 21, '数据科学2301', '数据科学与大数据技术', 76.5, '2023-09-01', '13800001003', '温州'),
(1004, '张敏', '女', 20, '数据科学2302', '数据科学与大数据技术', 59.0, '2023-09-01', '13800001004', '杭州'),
(1005, '刘洋', '男', 22, '数据科学2302', '数据科学与大数据技术', 81.0, '2023-09-01', '13800001005', '绍兴'),
(1006, '陈晨', '男', 19, '计算机2301', '计算机科学与技术', 67.5, '2023-09-01', '13800001006', '嘉兴'),
(1007, '杨帆', '女', 20, '计算机2301', '计算机科学与技术', 95.0, '2023-09-01', '13800001007', '杭州'),
(1008, '赵磊', '男', 21, '计算机2301', '计算机科学与技术', 54.0, '2023-09-01', '13800001008', '湖州'),
(1009, '周静', '女', 20, '大数据2301', '数据科学与大数据技术', 73.0, '2023-09-01', '13800001009', '台州'),
(1010, '吴昊', '男', 19, '大数据2301', '数据科学与大数据技术', 86.5, '2023-09-01', '13800001010', '金华'),
(1011, '徐丽', '女', 22, '大数据2301', '数据科学与大数据技术', 90.0, '2023-09-01', '13800001011', '衢州'),
(1012, '孙强', '男', 20, '数据科学2302', '数据科学与大数据技术', 48.0, '2023-09-01', '13800001012', '丽水');


-- ---------------- 分类 / 商品 ----------------

INSERT INTO categories (category_id, name, parent_id) VALUES
(1, '电子产品', NULL),
(4, '图书', NULL),
(5, '食品', NULL),
(6, '服饰', NULL);

INSERT INTO categories (category_id, name, parent_id) VALUES
(2, '手机', 1),
(3, '电脑', 1),
(7, '配件', 1);

INSERT INTO products (product_id, name, category_id, price, stock, status) VALUES
(1, '智能手机A', 2, 3999.0, 50, 'on_sale'),
(2, '智能手机B', 2, 2999.0, 2, 'on_sale'),
(3, '智能手机C', 2, 1999.0, 0, 'on_sale'),
(4, '轻薄本A', 3, 5999.0, 20, 'on_sale'),
(5, '游戏本B', 3, 8999.0, 8, 'on_sale'),
(6, '平板C', 3, 3299.0, 15, 'on_sale'),
(7, 'MySQL必知必会', 4, 59.9, 8, 'on_sale'),
(8, '数据库系统概念', 4, 128.0, 40, 'on_sale'),
(9, '大数据时代', 4, 45.0, 60, 'on_sale'),
(10, '坚果礼盒', 5, 99.0, 10, 'on_sale'),
(11, '咖啡豆', 5, 69.0, 120, 'on_sale'),
(12, '运动T恤', 6, 129.0, 200, 'on_sale'),
(13, '牛仔裤', 6, 299.0, 4, 'on_sale'),
(14, '蓝牙耳机', 7, 399.0, 3, 'on_sale'),
(15, '充电宝', 7, 199.0, 12, 'on_sale'),
(16, '旧款手机', 2, 999.0, 10, 'off_sale');


-- ---------------- 客户 ----------------

INSERT INTO customers (customer_id, name, gender, city, register_date, vip_level) VALUES
(1, '张伟', '男', '杭州', '2026-09-01', 2),
(2, '王芳', '女', '宁波', '2026-09-05', 1),
(3, '李娜', '女', '温州', '2026-09-10', 0),
(4, '张敏', '女', '杭州', '2026-09-15', 3),
(5, '刘洋', '男', '绍兴', '2026-09-20', 1),
(6, '陈晨', '男', '嘉兴', '2026-11-01', 0),
(7, '杨帆', '女', '杭州', '2026-11-05', 2),
(8, '赵磊', '男', '湖州', '2026-11-05', 0),
(9, '周静', '女', '台州', '2026-11-10', 1),
(10, '吴昊', '男', '金华', '2026-11-12', 0),
(11, '徐丽', '女', '衢州', '2026-11-28', 2),
(12, '孙强', '男', '丽水', '2026-12-01', 0);


-- ---------------- 订单 / 明细 ----------------

INSERT INTO orders (order_id, customer_id, order_date, status, total_amount, channel) VALUES
(1, 1, '2026-10-03 10:15:00', 'completed', 4118.8, 'app'),
(2, 2, '2026-10-05 14:20:00', 'completed', 6398.0, 'web'),
(3, 1, '2026-10-18 09:30:00', 'completed', 198.0, 'app'),
(4, 4, '2026-10-20 16:45:00', 'completed', 387.0, 'mini_program'),
(5, 3, '2026-10-25 11:10:00', 'cancelled', 1999.0, 'web'),
(6, 5, '2026-11-01 10:00:00', 'completed', 2999.0, 'app'),
(7, 1, '2026-11-03 20:15:00', 'completed', 196.2, 'app'),
(8, 2, '2026-11-05 13:40:00', 'shipped', 8999.0, 'web'),
(9, 6, '2026-11-06 09:05:00', 'pending', 299.0, 'mini_program'),
(10, 4, '2026-11-08 18:30:00', 'completed', 4300.0, 'app'),
(11, 7, '2026-11-10 12:00:00', 'completed', 179.7, 'web'),
(12, 7, '2026-11-11 21:10:00', 'completed', 6457.15, 'app'),
(13, 8, '2026-11-11 22:00:00', 'completed', 3257.0, 'app'),
(14, 9, '2026-11-12 10:20:00', 'cancelled', 3299.0, 'web'),
(15, 9, '2026-11-15 15:35:00', 'completed', 297.0, 'mini_program'),
(16, 10, '2026-11-18 11:45:00', 'shipped', 8999.0, 'app'),
(17, 1, '2026-12-01 09:00:00', 'completed', 437.0, 'app'),
(18, 2, '2026-12-02 14:10:00', 'paid', 3999.0, 'web'),
(19, 4, '2026-12-02 19:20:00', 'completed', 598.0, 'app'),
(20, 7, '2026-12-03 10:30:00', 'paid', 256.0, 'app'),
(21, 11, '2026-12-03 16:40:00', 'completed', 6058.9, 'mini_program'),
(22, 12, '2026-12-04 11:00:00', 'pending', 129.0, 'app'),
(23, 5, '2026-12-04 20:10:00', 'completed', 3198.0, 'web'),
(24, 3, '2026-12-05 09:50:00', 'paid', 3999.0, 'mini_program');

INSERT INTO order_items (item_id, order_id, product_id, quantity, unit_price, discount) VALUES
(1, 1, 1, 1, 3999.0, 0.0),
(2, 1, 7, 2, 59.9, 0.0),
(3, 2, 4, 1, 5999.0, 0.0),
(4, 2, 14, 1, 399.0, 0.0),
(5, 3, 10, 2, 99.0, 0.0),
(6, 4, 12, 3, 129.0, 0.0),
(7, 5, 3, 1, 1999.0, 0.0),
(8, 6, 2, 1, 2999.0, 0.0),
(9, 7, 8, 1, 128.0, 0.1),
(10, 7, 9, 2, 45.0, 0.1),
(11, 8, 5, 1, 8999.0, 0.0),
(12, 9, 13, 1, 299.0, 0.0),
(13, 10, 1, 1, 3999.0, 0.0),
(14, 10, 15, 2, 199.0, 0.0),
(15, 11, 7, 3, 59.9, 0.0),
(16, 12, 4, 1, 5999.0, 0.05),
(17, 12, 14, 2, 399.0, 0.05),
(18, 13, 2, 1, 2999.0, 0.0),
(19, 13, 12, 2, 129.0, 0.0),
(20, 14, 6, 1, 3299.0, 0.0),
(21, 15, 10, 3, 99.0, 0.0),
(22, 16, 5, 1, 8999.0, 0.0),
(23, 17, 11, 2, 69.0, 0.0),
(24, 17, 13, 1, 299.0, 0.0),
(25, 18, 1, 1, 3999.0, 0.0),
(26, 19, 15, 1, 199.0, 0.0),
(27, 19, 14, 1, 399.0, 0.0),
(28, 20, 8, 2, 128.0, 0.0),
(29, 21, 4, 1, 5999.0, 0.0),
(30, 21, 7, 1, 59.9, 0.0),
(31, 22, 12, 1, 129.0, 0.0),
(32, 23, 2, 1, 2999.0, 0.0),
(33, 23, 15, 1, 199.0, 0.0),
(34, 24, 1, 1, 3999.0, 0.0);


-- ---------------- 支付 / 退款 ----------------

INSERT INTO payments (payment_id, order_id, pay_time, method, amount, status) VALUES
(1, 1, '2026-10-03 10:15:00', 'alipay', 4118.8, 'success'),
(2, 2, '2026-10-05 14:20:00', 'wechat', 6398.0, 'success'),
(3, 3, '2026-10-18 09:30:00', 'alipay', 198.0, 'success'),
(4, 4, '2026-10-20 16:45:00', 'wechat', 387.0, 'success'),
(5, 6, '2026-11-01 10:00:00', 'wechat', 2899.0, 'success'),
(6, 7, '2026-11-03 20:15:00', 'alipay', 196.2, 'success'),
(7, 8, '2026-11-05 13:40:00', 'wechat', 8999.0, 'success'),
(8, 10, '2026-11-08 18:30:00', 'wechat', 4300.0, 'success'),
(9, 11, '2026-11-10 12:00:00', 'alipay', 179.7, 'success'),
(10, 12, '2026-11-11 21:10:00', 'wechat', 6457.15, 'success'),
(11, 13, '2026-11-11 22:00:00', 'alipay', 3257.0, 'success'),
(12, 15, '2026-11-15 15:35:00', 'alipay', 297.0, 'success'),
(13, 16, '2026-11-18 11:45:00', 'wechat', 8999.0, 'success'),
(14, 17, '2026-12-01 09:00:00', 'alipay', 437.0, 'success'),
(15, 18, '2026-12-02 14:10:00', 'wechat', 3999.0, 'success'),
(16, 19, '2026-12-02 19:20:00', 'alipay', 598.0, 'success'),
(17, 20, '2026-12-03 10:30:00', 'wechat', 256.0, 'success'),
(18, 21, '2026-12-03 16:40:00', 'alipay', 6058.9, 'success'),
(19, 23, '2026-12-04 20:10:00', 'alipay', 3198.0, 'success'),
(20, 24, '2026-12-05 09:50:00', 'wechat', 3999.0, 'success'),
(21, 5, '2026-10-25 11:12:00', 'wechat', 1999.0, 'success'),
(22, 22, '2026-12-04 11:02:00', 'alipay', 129.0, 'failed');

INSERT INTO refunds (refund_id, order_id, refund_time, amount, reason) VALUES
(1, 3, '2026-10-20 10:00:00', 250.0, '质量问题'),
(2, 11, '2026-11-13 09:30:00', 100.0, '尺码不合适'),
(3, 21, '2026-12-04 15:00:00', 1000.0, '七天无理由');

INSERT INTO refund_items (id, refund_id, product_id, quantity, amount) VALUES
(1, 1, 10, 2, 250.0),
(2, 2, 7, 1, 100.0),
(3, 3, 4, 1, 1000.0);


-- ---------------- 行为日志 ----------------

INSERT INTO events (event_id, customer_id, event_type, product_id, event_time) VALUES
(1, 1, 'view', 4, '2026-11-20 10:00:00'),
(2, 2, 'view', 7, '2026-11-20 11:00:00'),
(3, 3, 'view', 10, '2026-11-20 12:00:00'),
(4, 4, 'view', 13, '2026-11-20 13:00:00'),
(5, 5, 'view', 16, '2026-11-20 14:00:00'),
(6, 6, 'view', 3, '2026-11-20 15:00:00'),
(7, 7, 'view', 6, '2026-11-20 16:00:00'),
(8, 8, 'view', 9, '2026-11-20 09:00:00'),
(9, 9, 'view', 12, '2026-11-20 10:00:00'),
(10, 10, 'view', 15, '2026-11-20 11:00:00'),
(11, 11, 'view', 2, '2026-11-20 12:00:00'),
(12, 12, 'view', 5, '2026-11-20 13:00:00'),
(13, 1, 'cart', 6, '2026-11-21 11:15:00'),
(14, 2, 'cart', 11, '2026-11-21 12:15:00'),
(15, 3, 'cart', 16, '2026-11-21 13:15:00'),
(16, 4, 'cart', 5, '2026-11-21 14:15:00'),
(17, 5, 'cart', 10, '2026-11-21 15:15:00'),
(18, 6, 'cart', 15, '2026-11-21 16:15:00'),
(19, 7, 'cart', 4, '2026-11-21 17:15:00'),
(20, 8, 'cart', 9, '2026-11-21 10:15:00'),
(21, 9, 'cart', 14, '2026-11-21 11:15:00'),
(22, 1, 'order', 8, '2026-11-22 12:30:00'),
(23, 2, 'order', 15, '2026-11-22 13:30:00'),
(24, 3, 'order', 6, '2026-11-22 14:30:00'),
(25, 4, 'order', 13, '2026-11-22 15:30:00'),
(26, 5, 'order', 4, '2026-11-22 16:30:00'),
(27, 6, 'order', 11, '2026-11-22 17:30:00'),
(28, 7, 'order', 2, '2026-11-22 18:30:00'),
(29, 1, 'pay', 3, '2026-11-22 16:45:00'),
(30, 2, 'pay', 5, '2026-11-22 17:45:00'),
(31, 3, 'pay', 7, '2026-11-22 18:45:00'),
(32, 4, 'pay', 9, '2026-11-22 19:45:00'),
(33, 5, 'pay', 11, '2026-11-22 20:45:00');


-- ---------------- 组织 / 教务 ----------------

INSERT INTO departments (dept_id, dept_name) VALUES
(1, '技术部'),
(2, '数据部'),
(3, '市场部'),
(4, '财务部');

INSERT INTO employees (emp_id, name, dept_id, manager_id, salary, hire_date) VALUES
(1, '张总', 1, NULL, 30000.0, '2018-01-01'),
(2, '李经理', 2, 1, 20000.0, '2019-03-01'),
(6, '孙经理', 3, 1, 18000.0, '2019-06-01'),
(9, '郑经理', 4, 1, 17000.0, '2019-09-01'),
(3, '王主管', 2, 2, 15000.0, '2020-01-01'),
(4, '赵工', 2, 3, 12000.0, '2021-03-01'),
(5, '钱工', 2, 3, 11000.0, '2021-07-01'),
(7, '周专员', 3, 6, 9000.0, '2022-03-01'),
(8, '吴专员', 3, 6, 8500.0, '2022-07-01'),
(10, '冯会计', 4, 9, 10000.0, '2023-01-01');

INSERT INTO teachers (teacher_id, name, title, college) VALUES
(1, '刘教授', '教授', '计算机学院'),
(2, '陈副教授', '副教授', '计算机学院'),
(3, '赵讲师', '讲师', '数学学院'),
(4, '孙教授', '教授', '统计学院'),
(5, '周讲师', '讲师', '计算机学院');

INSERT INTO courses (course_id, name, credits, teacher_id) VALUES
(1, '数据库原理', 3, 1),
(2, '数据结构', 4, 2),
(3, '大数据技术', 3, 2),
(4, '概率论', 3, 3),
(5, '统计学', 3, 4),
(6, 'Python程序设计', 2, 5),
(7, '机器学习', 3, 4),
(8, '数据可视化', 2, 5);

INSERT INTO enrollments (student_id, course_id, semester, score) VALUES
(1001, 1, '2025-2026-1', 91.0),
(1001, 2, '2025-2026-1', 88.0),
(1001, 6, '2025-2026-1', 95.0),
(1002, 1, '2025-2026-1', 84.0),
(1002, 3, '2025-2026-1', 79.0),
(1003, 1, '2025-2026-1', 72.0),
(1003, 5, '2025-2026-1', 68.0),
(1004, 1, '2025-2026-1', 58.0),
(1004, 2, '2025-2026-1', 61.0),
(1005, 3, '2025-2026-1', 82.0),
(1005, 7, '2025-2026-1', 75.0),
(1006, 2, '2025-2026-1', 66.0),
(1006, 6, '2025-2026-1', 70.0),
(1007, 1, '2025-2026-1', 96.0),
(1007, 7, '2025-2026-1', 93.0),
(1008, 2, '2025-2026-1', 51.0),
(1008, 6, '2025-2026-1', 57.0),
(1009, 3, '2025-2026-1', 74.0),
(1009, 8, '2025-2026-1', 80.0),
(1010, 1, '2025-2026-1', 87.0),
(1010, 8, '2025-2026-1', 90.0),
(1011, 1, '2025-2026-1', 92.0),
(1011, 5, '2025-2026-1', 89.0),
(1012, 2, '2025-2026-1', 46.0),
(1012, 6, '2025-2026-1', 52.0);


-- ============================================================
-- 数据说明
-- ------------------------------------------------------------
-- 1) 正常数据：orders.total_amount 与 order_items 汇总一致；
-- 2) 故意预留的异常（供工作级数据质量题）：
--    - order_id = 10：订单总额 4300.00，明细汇总 4397.00，差 97.00；
--    - order_id = 6 ：支付金额 2899.00，订单金额 2999.00，差 100.00；
--    - order_id = 5 ：订单已取消，却存在成功支付 1999.00；
--    - order_id = 3 ：退款 250.00，支付 198.00，退款大于支付。
-- 3) 分析基准日：2026-12-05。
-- ============================================================

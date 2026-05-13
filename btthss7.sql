create database btthss7;
use btthss7;

CREATE TABLE Courses (
  course_id INT PRIMARY KEY AUTO_INCREMENT,
  course_name VARCHAR(100) NOT NULL,
  duration VARCHAR(50),
  status ENUM('Hoạt động','Không hoạt động') DEFAULT 'Hoạt động'
);

CREATE TABLE Subjects (
  subject_id CHAR(4) PRIMARY KEY,
  subject_name VARCHAR(100),
  credits INT,
  status ENUM('Hoạt động','Không hoạt động') DEFAULT 'Hoạt động',
  course_id INT NULL,
  FOREIGN KEY(course_id) REFERENCES Courses(course_id)
);

CREATE TABLE Students (
  student_id CHAR(5) PRIMARY KEY,
  student_name VARCHAR(100),
  birth_year INT,
  gender ENUM('Nam','Nữ'),
  phone VARCHAR(15) UNIQUE,
  address VARCHAR(100),
  status ENUM('Đang học','Bảo lưu','Đình chỉ','Tốt nghiệp') DEFAULT 'Đang học'
);

CREATE TABLE Registrations (
  reg_id INT PRIMARY KEY AUTO_INCREMENT,
  subject_id CHAR(4),
  student_id CHAR(5),
  score DECIMAL(4,2),
  reg_date DATE,
  FOREIGN KEY(subject_id) REFERENCES Subjects(subject_id),
  FOREIGN KEY(student_id) REFERENCES Students(student_id)
);

CREATE TABLE CitizenCards (
  card_id INT PRIMARY KEY AUTO_INCREMENT,
  student_id CHAR(5) UNIQUE,
  card_number VARCHAR(12) UNIQUE,
  issue_date DATE,
  issue_place VARCHAR(100),
  FOREIGN KEY(student_id) REFERENCES Students(student_id)
);

insert into courses(course_name, duration, status)
values
('cong nghe thong tin', '4 nam', 'Hoạt động'),
('quan tri kinh doanh', '4 nam', 'Hoạt động'),
('ke toan', '3 nam', 'Hoạt động'),
('ngon ngu anh', '4 nam', 'Không hoạt động'),
('du lich', '3 nam', 'Hoạt động');

insert into subjects(subject_id, subject_name, credits, status, course_id)
values
('MH01', 'toan', 2, 'Hoạt động', 1),
('MH02', 'van', 3, 'Hoạt động', 1),
('MH03', 'anh van', 2, 'Không hoạt động', 2),
('MH04', 'lap trinh c', 4, 'Hoạt động', 1),
('MH05', 'marketing', 3, 'Hoạt động', null);

insert into students(student_id, student_name, birth_year, gender, phone, address, status)
values
('SV001', 'nguyen van a', 2003, 'Nam', '0901111111', 'ha noi', 'Đang học'),
('SV002', 'tran thi b', 2002, 'Nữ', '0902222222', 'hai phong', 'Bảo lưu'),
('SV003', 'le van c', 2004, 'Nam', '0903333333', 'da nang', 'Đang học'),
('SV004', 'pham thi d', 2001, 'Nữ', '0904444444', 'ha nam', 'Tốt nghiệp'),
('SV005', 'hoang van e', 2003, 'Nam', '0905555555', 'nam dinh', 'Đình chỉ');

insert into citizencards(student_id, card_number, issue_date, issue_place)
values
('SV001', '001111111111', '2021-01-01', 'ha noi'),
('SV002', '002222222222', '2021-02-01', 'hai phong'),
('SV003', '003333333333', '2021-03-01', 'da nang'),
('SV004', '004444444444', '2021-04-01', 'ha nam'),
('SV005', '005555555555', '2021-05-01', 'nam dinh');

insert into registrations(subject_id, student_id, score, reg_date)
values
('MH01', 'SV001', 8.5, '2025-01-01'),
('MH02', 'SV001', 7.0, '2025-01-03'),
('MH01', 'SV002', 6.5, '2025-01-04'),
('MH04', 'SV003', 9.0, '2025-01-05'),
('MH02', 'SV004', 5.5, '2025-01-06');

update subjects
set subject_name = 'toan cao cap',
    credits = 3
where subject_id = 'MH01';

delete from subjects
where status = 'Không hoạt động';

select student_id, student_name, phone, address
from students;

select subject_id, subject_name, credits
from subjects
where course_id is null;

select distinct course_id
from subjects
where course_id is not null;

select s.student_id,
       s.student_name,
       r.reg_date,
       sub.subject_name,
       r.score,
       c.card_number
from registrations r
join students s on r.student_id = s.student_id
join subjects sub on r.subject_id = sub.subject_id
join citizencards c on s.student_id = c.student_id
order by s.birth_year desc;

select sub.subject_id,
       sub.subject_name,
       count(r.reg_id) as tong_lan_dangky
from subjects sub
left join registrations r on sub.subject_id = r.subject_id
group by sub.subject_id, sub.subject_name;

select c.course_id,
       c.course_name,
       count(sub.subject_id) as so_monhoc
from courses c
left join subjects sub on c.course_id = sub.course_id
group by c.course_id, c.course_name;

select s.student_id,
       s.student_name,
       avg(r.score) as diem_trungbinh
from students s
join registrations r on s.student_id = r.student_id
group by s.student_id, s.student_name;

select sub.subject_id,
       sub.subject_name,
       c.course_name
from subjects sub
join courses c on sub.course_id = c.course_id
join registrations r on sub.subject_id = r.subject_id
group by sub.subject_id, sub.subject_name, c.course_name
having avg(r.score) > 5;

select s.student_id,
       s.student_name,
       sub.subject_name,
       r.score
from registrations r
join students s on r.student_id = s.student_id
join subjects sub on r.subject_id = sub.subject_id
where r.score = (
    select max(score)
    from registrations
);

select s.student_id,
       s.student_name,
       year(curdate()) - s.birth_year as tuoi,
       sub.subject_name,
       c.course_name
from registrations r
join students s on r.student_id = s.student_id
join subjects sub on r.subject_id = sub.subject_id
join courses c on sub.course_id = c.course_id
where r.subject_id = (
    select subject_id
    from registrations
    group by subject_id
    order by avg(score) desc
    limit 1
);


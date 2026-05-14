	CREATE DATABASE StudentDB;
	USE StudentDB;

	-- 1. Bảng Khoa
	CREATE TABLE Department (
		DeptID VARCHAR(5) PRIMARY KEY,
		DeptName VARCHAR(50) NOT NULL
	);

	-- 2. Bảng SinhVien
	CREATE TABLE Student (
		StudentID VARCHAR(6) PRIMARY KEY,
		FullName VARCHAR(50),
		Gender VARCHAR(10),
		BirthDate DATE,
		DeptID VARCHAR(5),
		FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
	);

	-- 3. Bảng MonHoc
	CREATE TABLE Course (
		CourseID VARCHAR(6) PRIMARY KEY,
		CourseName VARCHAR(50),
		Credits INT
	);

	-- 4. Bảng DangKy
	CREATE TABLE Enrollment (
		StudentID VARCHAR(6),
		CourseID VARCHAR(6),
		Score DECIMAL(4,2), 
		PRIMARY KEY (StudentID, CourseID),
		FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
		FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
	);

	-- Chèn dữ liệu mẫu
	INSERT INTO Department VALUES
	('IT','Information Technology'),
	('BA','Business Administration'),
	('ACC','Accounting');

	INSERT INTO Student VALUES
	('S00001','Nguyen An','Male','2003-05-10','IT'),
	('S00002','Tran Binh','Male','2003-06-15','IT'),
	('S00003','Le Hoa','Female','2003-08-20','BA'),
	('S00004','Pham Minh','Male','2002-12-12','ACC'),
	('S00005','Vo Lan','Female','2003-03-01','IT'),
	('S00006','Do Hung','Male','2002-11-11','BA'),
	('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
	('S00008','Tran Phuc','Male','2003-09-09','IT');
-- Câu 1: Tạo View ViewStudentBasic hiển thị: StudentID, FullName, và DeptName. Sau đó viết lệnh truy vấn toàn bộ dữ liệu từ View này.
create or replace view ViewStudentBasic as
select
s.StudentID,
s.FullName,
d.DeptName
from Student s
join Department d on s.DeptID = d.DeptID;
select * from ViewStudentBasic;
-- Câu 2: Tạo một Regular Index tên là idxFullName cho cột FullName của bảng Student.
create index idxFullName on Student(Fullname);

show index from Student;

-- Câu 3: Viết Stored Procedure GetStudentsIT (không có tham số).
delimiter //
create procedure GetStudentsIT()
begin
select
s.StudentID,
s.FullName,
d.DeptName
from Student s
join Department d on s.DeptID = d.DeptID
where d.DeptName = "Information Technology";

end //
delimiter ;
call GetStudentsIT();

-- câu 4
create or replace view ViewStudentCountByDept as
select
d.DeptName,
count(s.StudentID) as TotalStudents
from Department d 
left join student s on d.DeptID = s.DeptID
group by d.DeptName;

select 
* from ViewStudentCountByDept
where TotalStudents = (select max(TotalStudents) from ViewStudentCountByDept);
-- câu 5
-- a) Tạo Stored Procedure với tham số varCourseID
DELIMITER //
CREATE PROCEDURE GetTopScoreStudent(IN varCourseID VARCHAR(6))
BEGIN
    SELECT 
        S.StudentID, 
        S.FullName, 
        E.CourseID, 
        E.Score
    FROM Student S
    JOIN Enrollment E ON S.StudentID = E.StudentID
    WHERE E.CourseID = varCourseID
    AND E.Score = (
        SELECT MAX(Score) 
        FROM Enrollment 
        WHERE CourseID = varCourseID
    );
END //

DELIMITER ;

CALL GetTopScoreStudent('C001');

-- câu 6
CREATE OR REPLACE VIEW ViewITEnrollmentDB AS
SELECT 
    E.StudentID, 
    E.CourseID, 
    E.Score,
    S.DeptID
FROM Enrollment E
JOIN Student S ON E.StudentID = S.StudentID
WHERE S.DeptID = 'IT' AND E.CourseID = 'C001'
WITH CHECK OPTION;

DELIMITER //

CREATE PROCEDURE UpdateScoreITDB(
    IN varStudentID VARCHAR(6),
    INOUT inoutNewScore DECIMAL(4,2)
)
BEGIN
    -- kiểm tra nếu điểm > 10 thì gán lại bằng 10
    IF inoutNewScore > 10 THEN
        SET inoutNewScore = 10;
    END IF;
    UPDATE ViewITEnrollmentDB
    SET Score = inoutNewScore
    WHERE StudentID = varStudentID;
END //

DELIMITER ;




create database if not exists Learning;
#创建数据库
show databases ;
#展示数据库
use Learning;
#使用数据库
create table student(
    sid int primary key auto_increment not null ,
    sname varchar(20) not null ,
    gender char(1) default 'M',
    major varchar(30) not null
);
create table course (
    cid int primary key auto_increment not null ,
    cname varchar(40) not null unique,
    credit decimal(3,1) default 2.0,
    capacity int default 30,
    selected int default 0 ,
    constraint chk_course_selected check ( selected >= 0 and selected <= capacity )
);
create table enrollment (
    enr_sid int ,
    enr_cid int ,
    score decimal(4,1) null ,
    enroll_date date not null ,
    constraint primary key (enr_sid , enr_cid),
    constraint for_enr_sid foreign key (enr_sid) references student(sid)
                        on update cascade
                        on delete cascade ,
    constraint for_enr_cid foreign key (enr_cid) references course(cid)
                        on update cascade
                        on delete cascade ,
    constraint chk_enr_score check ( score >= 0 and score <= 100 )
)comment '选课中间表';

insert into student (sid, sname, gender, major) values
                                                    (1,'张三','M','计算机'),
                                                    (2,'李四','F','数学'),
                                                    (3,'王五','M','英语'),
                                                    (4,'赵六','F','计算机');

INSERT INTO course(cid, cname, credit, capacity, selected) VALUES
                                                               (1, 'MySQL数据库', 3.0, 3, 3),
                                                               (2, '高等数学', 4.0, 4, 2),
                                                               (3, '大学英语', 2.0, 3, 1),
                                                               (4, 'Python基础', 2.5, 2, 0);

INSERT INTO enrollment(enr_sid, enr_cid, score, enroll_date) VALUES
                                                         (1, 1, 88.0, '2025-03-01'),
                                                         (1, 2, 92.0, '2025-03-02'),
                                                         (2, 1, 76.0, '2025-03-01'),
                                                         (2, 3, 55.0, '2025-03-03'),
                                                         (3, 2, 81.0, '2025-03-04'),
                                                         (4, 1, NULL, '2025-03-05');

# 添加索引并查看索引
create index idx_enr_cid_score on enrollment (enr_cid, score);
show index from enrollment;
explain select * from enrollment where enr_sid = 1 order by score desc ;

# 创建视图并查看视图
create view v_student_course_score as
select enr_sid , s.sname , enr_cid , c.cname , enr.score , enr.enroll_date
from enrollment enr
join course c on enr.enr_cid = c.cid
join student s on enr_sid = s.sid;
#列出当前数据库里所有视图
show full tables where Table_type = 'VIEW';
# 查看视图的定义sql语言
show create view v_student_course_score;

select * from v_student_course_score;
select * from v_student_course_score
where score < 60 or score is null;

#创建函数
delimiter $$

create function grade_level (num decimal(4,1))
returns varchar(10)
deterministic
begin
    declare my_level varchar(10);
    if num is null then
        set my_level = '未考';
    elseif num >= 90 then
        set my_level = '优秀';
    elseif num >= 80 then
        set my_level = '良好';
    elseif num >= 60 then
        set my_level = '及格';
    else
        set my_level = '不及格';
    end if ;
    return my_level;
end $$

delimiter ;

# 函数验收
select enr_sid, enr_cid, score, grade_level(score) as level
from enrollment;

select grade_level(85) , grade_level(59) , grade_level(null);

show function status
where Db = 'learning' and Name = 'grade_level';

# 事务练习
start transaction;

select course.selected ,
       course.capacity
from course
where cid = 4;

insert into enrollment (enr_sid, enr_cid, score, enroll_date)
VALUES (4,4,null,curdate());

update course
set selected = selected + 1
where cid = 4;

commit;

select *
from enrollment
where enr_sid = 4 and enr_cid = 4;

select cid, cname, selected, capacity
from course
where cid = 4;

select count(*) as total_enrollment
from enrollment;

select count(*) as before_count
from enrollment;

start transaction ;

insert into enrollment (enr_sid, enr_cid, score, enroll_date)
VALUES (1,1,99.0,curdate());

rollback;

select count(*) as after_count
from enrollment;

select * from enrollment where enr_sid = 1 and enr_cid = 1;
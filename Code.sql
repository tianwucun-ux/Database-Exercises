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
                        ,
    constraint chk_enr_score check ( score >= 0 and score <= 100 )
)comment '选课中间表';

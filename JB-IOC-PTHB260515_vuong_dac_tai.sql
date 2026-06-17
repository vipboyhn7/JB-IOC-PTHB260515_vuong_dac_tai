-- JB-IOC-PTHB260515

create database edu_smart;

create table hoc_vien
(
    ma_hoc_vien  varchar(10) primary key,
    ten_hoc_vien varchar(100) not null,
    email        varchar(100) unique,
    sdt          varchar(15),
    ngay_sinh    date
);

create table khoa_hoc
(
    ma_khoa_hoc       varchar(10) primary key,
    ten_khoa_hoc      varchar(100) not null,
    the_loai          varchar(50),
    hoc_phi           numeric(10, 2) check ( hoc_phi >= 0 ),
    so_luong_hoc_vien int default 0
);

create table dang_ky_hoc
(
    ma_dang_ky   varchar(10) primary key,
    ma_hoc_vien  varchar(10) references hoc_vien (ma_hoc_vien) not null,
    ma_khoa_hoc  varchar(10) references khoa_hoc (ma_khoa_hoc) not null,
    ngay_dang_ky date default current_date,
    trang_thai   varchar(50)
);

create table thanh_toan
(
    ma_thanh_toan   varchar(10) primary key,
    ma_dang_ky      varchar(10) references dang_ky_hoc (ma_dang_ky) not null,
    phuong_thuc     varchar(50),
    ngay_thanh_toan date,
    so_tien         numeric(10, 2) check ( so_tien >= 0 )
);

insert into hoc_vien(ma_hoc_vien, ten_hoc_vien, email, sdt, ngay_sinh)
values ('S001', 'Nguyen Van An', 'an.n@example.com', '0981234567', '1999-10-11'),
       ('S002', 'Tran Thi Binh', 'binh.t@example.com', '0902345678', '1992-01-02'),
       ('S003', 'Le Minh Chau', 'chau.l@example.com', '0913456789', '2001-11-02'),
       ('S004', 'Pham Quoc Dat', 'dat.p@example.com', '0984567890', '1998-02-11'),
       ('S005', 'Vo Thanh Em', 'em.v@example.com', '0935678901', '1998-03-02');

insert into khoa_hoc(ma_khoa_hoc, ten_khoa_hoc, the_loai, hoc_phi)
values ('C001', 'Python Basic', 'Lập trình', 1200000),
       ('C002', 'Digital Mkt', 'Marketing', 850000),
       ('C003', 'Data Analysis', 'Phân tích dữ liệu', 1500000),
       ('C004', 'UI/UX Design', 'Thiết kế', 1000000),
       ('C005', 'Advanced Java', 'Lập trình', 1800000);

insert into dang_ky_hoc(ma_dang_ky, ma_hoc_vien, ma_khoa_hoc, ngay_dang_ky, trang_thai)
values ('EN001', 'S001', 'C001', '2025-06-01', 'Đang học'),
       ('EN002', 'S002', 'C001', '2025-06-02', 'Hoàn thành'),
       ('EN003', 'S003', 'C001', '2025-06-03', 'Hoàn thành'),
       ('EN004', 'S004', 'C004', '2025-06-04', 'Đã hủy'),
       ('EN005', 'S005', 'C005', '2025-06-05', 'Đang học');

insert into thanh_toan(ma_thanh_toan, ma_dang_ky, phuong_thuc, ngay_thanh_toan, so_tien)
values ('PA001', 'EN001', 'Credit Card', '2025-06-01', 1200000),
       ('PA002', 'EN002', 'E-Wallet', '2025-06-02', 1200000),
       ('PA003', 'EN003', 'Bank Transfer', '2025-06-04', 1200000),
       ('PA004', 'EN004', 'Credit Card', '2025-06-05', 850000);


select *
from hoc_vien;
select *
from khoa_hoc;
select *
from dang_ky_hoc;
select *
from thanh_toan;

--IV. Thao tác nghiệp vụ
--1. Cập nhật học phí:
update khoa_hoc
set hoc_phi = hoc_phi * 0.8
where the_loai = 'Lập trình';

--2. Hủy đăng ký học:
delete
from thanh_toan
where ma_dang_ky = (select ma_dang_ky from dang_ky_hoc where ma_hoc_vien = 'S001');

delete
from dang_ky_hoc
where ma_hoc_vien = 'S001';

delete
from hoc_vien
where ma_hoc_vien = 'S001';

--3. Báo cáo danh sách đã thanh toán:
select dkh.ma_dang_ky, hv.ten_hoc_vien, kh.ten_khoa_hoc, tt.ngay_thanh_toan, tt.so_tien
from dang_ky_hoc dkh
         join hoc_vien hv on hv.ma_hoc_vien = dkh.ma_hoc_vien
         join khoa_hoc kh on kh.ma_khoa_hoc = dkh.ma_khoa_hoc
         join thanh_toan tt on dkh.ma_dang_ky = tt.ma_dang_ky
where tt.ngay_thanh_toan notnull
order by tt.ngay_thanh_toan desc;

--4. Tìm kiếm học viên quên thông tin:
select *
from hoc_vien
where sdt ilike '098%'
  and ngay_sinh between '1998-01-01' and '1998-12-31';

--5. Hiển thị danh sách lên Web (Phân trang):
select ma_khoa_hoc, ten_khoa_hoc, hoc_phi
from khoa_hoc
order by ma_khoa_hoc
limit 2 offset 2;


--V. Báo cáo & phân tích nghiệp vụ
--1. Xuất biên lai tổng hợp:
select hv.ma_hoc_vien, hv.ten_hoc_vien, kh.ten_khoa_hoc, tt.so_tien
from dang_ky_hoc dkh
         join hoc_vien hv on hv.ma_hoc_vien = dkh.ma_hoc_vien
         join khoa_hoc kh on kh.ma_khoa_hoc = dkh.ma_khoa_hoc
         left join thanh_toan tt on dkh.ma_dang_ky = tt.ma_dang_ky;

--2. Tính KPI & Khóa học "Best-seller":
select kh.ma_khoa_hoc, kh.ten_khoa_hoc, count(dkh.ma_khoa_hoc) as so_luong_dang_ky, sum(tt.so_tien) as doanh_thu
from khoa_hoc kh
         join dang_ky_hoc dkh on kh.ma_khoa_hoc = dkh.ma_khoa_hoc
         join thanh_toan tt on dkh.ma_dang_ky = tt.ma_dang_ky
group by kh.ma_khoa_hoc, kh.ten_khoa_hoc
having count(dkh.ma_khoa_hoc) >= 2;

--3. Thanh tra học phí (Nợ cước):
select dkh.ma_dang_ky, hv.ma_hoc_vien, hv.ten_hoc_vien, dkh.ngay_dang_ky
from dang_ky_hoc dkh
         join hoc_vien hv on hv.ma_hoc_vien = dkh.ma_hoc_vien
         left join thanh_toan tt on dkh.ma_dang_ky = tt.ma_dang_ky
where tt.so_tien is null;

--4. Phân tích khách hàng thân thiết (VIP):
select hv.ma_hoc_vien, hv.ten_hoc_vien, hv.email, sum(tt.so_tien) as tong_tien
from hoc_vien hv
         join dang_ky_hoc dkh on hv.ma_hoc_vien = dkh.ma_hoc_vien
         left join thanh_toan tt on dkh.ma_dang_ky = tt.ma_dang_ky
group by hv.ma_hoc_vien, hv.ten_hoc_vien, hv.email
having sum(tt.so_tien) >= 1000000;


--VI. View, Trigger, Function/Procedure – Hướng nghiệp vụ thực tế
--1. View: Khóa học mới ghi danh – vw_RecentEnrollments
create or replace view vw_RecentEnrollments as
select hv.ten_hoc_vien, kh.ten_khoa_hoc, dkh.ngay_dang_ky, dkh.trang_thai
from dang_ky_hoc dkh
         join hoc_vien hv on dkh.ma_hoc_vien = hv.ma_hoc_vien
         join khoa_hoc kh on kh.ma_khoa_hoc = dkh.ma_khoa_hoc
order by dkh.ngay_dang_ky desc;

select *
from vw_recentenrollments;

--2. View: Doanh thu khóa học cao – vw_HighRevenueCourses
create or replace view vw_HighRevenueCourses as
select kh.ten_khoa_hoc, kh.the_loai, sum((tt.so_tien)) as tong_doanh_thu
from dang_ky_hoc dkh
         join khoa_hoc kh on kh.ma_khoa_hoc = dkh.ma_khoa_hoc
         join thanh_toan tt on dkh.ma_dang_ky = tt.ma_dang_ky
group by kh.ten_khoa_hoc, kh.the_loai
having sum(tt.so_tien) > 1000000
order by tong_doanh_thu desc;

select *
from vw_HighRevenueCourses;

--3. Trigger: Kiểm tra logic ngày thanh toán – tg_check_payment_date
create or replace function check_payment_date()
    returns trigger
    language plpgsql
as
$$
declare
    v_ngay_dang_ky date;
begin
    select ngay_dang_ky
    into v_ngay_dang_ky
    from dang_ky_hoc
    where ma_dang_ky = new.ma_dang_ky;

    if new.ngay_thanh_toan < v_ngay_dang_ky then
        raise exception 'Ngày thanh toán không được trước ngày đăng ký... vui lòng kiểm tra lại thông tin... ';
    end if;

    return new;
end;
$$;

create or replace trigger tg_check_payment_date
    before insert or update
    on thanh_toan
    for each row
execute function check_payment_date();

insert into thanh_toan(ma_thanh_toan, ma_dang_ky, phuong_thuc, ngay_thanh_toan, so_tien)
values ('PA007', 'EN005', 'W-let', '2025-06-03', 1200000);

update thanh_toan
set ngay_thanh_toan = '2025-06-01'
where ma_thanh_toan = 'PA003';

--4. Trigger: Cập nhật sĩ số lớp học – tg_update_student_count
create or replace function update_student_count()
    returns trigger
    language plpgsql
as
$$
begin
    update khoa_hoc
    set so_luong_hoc_vien = so_luong_hoc_vien + 1
    where ma_khoa_hoc = new.ma_khoa_hoc;

    return new;
end;
$$;

create or replace trigger tg_update_student_count
    after insert
    on dang_ky_hoc
    for each row
execute function update_student_count();

insert into dang_ky_hoc(ma_dang_ky, ma_hoc_vien, ma_khoa_hoc, ngay_dang_ky, trang_thai)
values ('EN007', 'S003', 'C002', '2026-06-19', 'Đang học');

--5. Procedure: Thêm khóa học mới – sp_add_course
--Viết procedure nhận tham số đầu vào (mã KH, tên KH, thể loại, học phí) và chèn vào bảng Courses (mặc định số lượng HV bằng 0)
create or replace procedure sp_add_course(
    p_ma_khoa_hoc varchar(10),
    p_ten_khoa_hoc varchar(100),
    p_the_loai varchar(50),
    p_hoc_phi numeric(10, 2)
)
    language plpgsql
as
$$
begin
    insert into khoa_hoc(ma_khoa_hoc, ten_khoa_hoc, the_loai, hoc_phi)
    values (p_ma_khoa_hoc, p_ten_khoa_hoc, p_the_loai, p_hoc_phi);

    raise notice 'Thêm khóa học thành công';
end;
$$;

call sp_add_course('C006', 'Học nấu ăn', 'Kỹ năng sống', 3000000);

--6. Procedure: Chuyển đổi khóa học – sp_switch_course
create or replace procedure sp_switch_course(
    p_ma_dang_ky varchar(10),
    p_ma_khoa_hoc_moi varchar(10)
)
    language plpgsql
as
$$
declare
    v_ma_khoa_hoc_cu varchar(10);
begin

    select ma_khoa_hoc
    into v_ma_khoa_hoc_cu
    from dang_ky_hoc
    where ma_dang_ky = p_ma_dang_ky;

    update dang_ky_hoc
    set ma_khoa_hoc = p_ma_khoa_hoc_moi
    where ma_dang_ky = p_ma_dang_ky;

    update khoa_hoc
    set so_luong_hoc_vien = so_luong_hoc_vien - 1
    where ma_khoa_hoc = v_ma_khoa_hoc_cu;

    update khoa_hoc
    set so_luong_hoc_vien = so_luong_hoc_vien + 1
    where ma_khoa_hoc = p_ma_khoa_hoc_moi;

    raise notice 'Sửa thông tin thành công';
end;
$$;

call sp_switch_course('EN007', 'C001');
create database hackathon21;
use hackathon21;


-- khong phai chat dau em tao bang sai roi xoa di thoi
drop table claim_Processing_Log;
drop table claims;
drop table policies;
drop table insurance_Packages;
drop table customers;
-- PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU (25 ĐIỂM)
--   Bảng 1 (Customers): Mã khách hàng, Họ tên, Số điện thoại (Unique), Email, Ngày tham gia (Mặc định ngày hiện tại).
create table customers(
   Customer_ID varchar(5) primary key , 
   Full_Name varchar(255) not null, 
   Phone_Number varchar(11) not null unique, 
   Email varchar(255) not null unique,
   Join_Date date not null
);
--   - Bảng 2 (Insurance_Packages): Mã gói bảo hiểm, Tên gói (Ví dụ: 'Sức khỏe', 'Ô tô', 'Nhân thọ'), Hạn mức chi trả tối đa (Phải > 0), Phí bảo hiểm cơ bản.
create table insurance_Packages(
   Package_ID varchar(5) primary key, 
   Package_Name varchar(255) not null, 
   Max_Limit decimal(12,2) not null, 
   Base_Premium  decimal(12,2) not null
);
--   - Bảng 3 (Policies): Mã hợp đồng, Mã khách hàng, Mã gói bảo hiểm, Ngày bắt đầu, Ngày kết thúc, Trạng thái (Ví dụ: 'Active', 'Expired', 'Cancelled').
--   - Tạo khoá ngoại giữa 2 bảng Customers và Policies.
--   - Tạo khoá ngoại giữa 2 bảng  Insurance_Packages và Policies
create table policies(
   Policy_ID varchar(6) primary key,
   Customer_ID varchar(5) not null, 
   Package_ID  varchar(5) not null, 
   Start_Date date not null, 
   End_Date date not null,
   Status enum("Active", "Expired", "Cancelled") not null,
   foreign key(Customer_ID) references customers(Customer_ID),
   foreign key(Package_ID) references insurance_Packages(Package_ID)
);
--   - Bảng 4 (Claims): Mã yêu cầu bồi thường, Mã hợp đồng, Ngày yêu cầu, Số tiền yêu cầu (Phải > 0), Trạng thái duyệt ('Pending', 'Approved', 'Rejected').
--   Tạo khoá ngoại giữa các bảng Policies, Claims và Claim_Processing_Log
create table claims(
   Claim_ID varchar(6) primary key , 
   Policy_ID varchar(6) not null, 
   Claim_Date date not null, 
   Claim_Amount decimal(12,2) not null check(Claim_Amount > 0), 
   Status enum("Pending", "Approved", "Rejected") not null,
   foreign key(Policy_ID ) references policies(Policy_ID) on delete cascade
);
 -- - Bảng 5 (Claim_Processing_Log): Mã nhật ký, Mã yêu cầu, Nội dung xử lý, Thời điểm ghi nhận, Người xử lý.
 create table claim_Processing_Log(
   Log_ID varchar(4) primary key , 
   Claim_ID varchar(6) not null, 
   Action_Detail text not null, 
   Recorded_At datetime default current_timestamp, 
   Processor varchar(255) not null,
   foreign key(Claim_ID) references claims(Claim_ID)
 );
 
 -- DML insert dữ liệu mẫu
 -- Bảng Customers
insert into customers(Customer_ID, Full_Name, Phone_Number, Email, Join_Date)
values 
    ('C001', 'Nguyen Hoang Long', '0901112223','long.nh@gmail.com', '2024-01-15' ),
	('C002', 'Tran Thi Kim Anh', '0988877766','anh.tk@yahoo.com', '2024-03-10' ),
    ('C003', 'Le Hoang Nam', '0903334445','nam.lh@outlook.com', '2025-05-20' ),
	('C004', 'Pham Minh Duc', '0355556667','duc.pm@gmail.com', '2025-08-12' ),
	('C005', 'Hoang Thu Thao', '0779998881','thao.ht@gmail.com', '2026-01-01' );
    
-- Bảng Insurance_Packages
insert into insurance_Packages(Package_ID, Package_Name, Max_Limit, Base_Premium)
values
    ('PKG01', 'Bảo hiểm Sức khỏe Gold', 500000000, 5000000),
	('PKG02', 'Bảo hiểm Ô tô Liberty', 1000000000, 15000000),
	('PKG03', 'Bảo hiểm Nhân thọ An Bình', 2000000000, 25000000),
    ('PKG04', 'Bảo hiểm Du lịch Quốc tế', 100000000, 1000000),
    ('PKG05', 'Bảo hiểm Tai nạn 24/7', 200000000, 2500000);
    
-- Bảng Policies
insert into  policies(Policy_ID, Customer_ID, Package_ID, Start_Date, End_Date, Status)
values 
    ('POL101', 'C001', 'PKG01', '2024-01-15', '2025-01-15', 'Expired'),
    ('POL102', 'C002', 'PKG02', '2024-03-10', '2026-03-10', 'Active'),
    ('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'),
    ('POL104', 'C004', 'PKG04', '2025-08-12', '2025-08-12', 'Expired'),
    ('POL105', 'C005', 'PKG01', '2026-01-01', '2027-01-01', 'Active');

-- Bảng Claims
insert into claims(Claim_ID, Policy_ID, Claim_Date, Claim_Amount, Status)
values 
   ('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
   ('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
   ('CLM903', 'POL101', '2024-11-5', 5500000, 'Approved'),
   ('CLM904', 'POL105', '2024-01-15', 2000000, 'Rejected'),
   ('CLM905', 'POL102', '2024-02-10', 120000000, 'Approved');
   
-- bang Claim_Processing_Log
insert into claim_Processing_Log(Log_ID, Claim_ID, Action_Detail, Recorded_At, Processor)   
values 
   ('L001', 'CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00', 'Admin_01'),
   ('L002', 'CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30', 'Admin_01'),
   ('L003', 'CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00', 'Admin_02'),
   ('L004', 'CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2026-01-16 16:00', 'Admin_03'),
   ('L005', 'CLM905', 'Đã thanh toán qua chuyển khoản', '2025-02-15 08:30', 'Accountant_01');

--   - Viết câu lệnh tăng phí bảo hiểm cơ bản thêm 15% cho các gói bảo hiểm có hạn mức chi trả trên 500.000.000 VNĐ.
update insurance_Packages
set Base_Premium  = Base_Premium + Base_Premium * 0.15
where Max_Limit > 500000000;

select * from insurance_Packages;
--   - Viết câu lệnh xóa các nhật ký xử lý bồi thường (Claim_Processing_Log) được ghi nhận trước ngày 20/6/2025.
delete from claim_Processing_Log
where Recorded_At < '2025-6-20';

select * from claim_Processing_Log;

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN (15 ĐIỂM)
--  - Câu 1: Liệt kê thông tin các hợp đồng có trạng thái 'Active' và có ngày kết thúc trong năm 2026.
select * from policies
where Status = 'Active' and End_Date >= '2026-01-01' and  End_Date <= '2026-12-31';
--  - Câu 2: Lấy thông tin khách hàng (Họ tên, Email) có tên chứa chữ 'Hoàng' và tham gia bảo hiểm từ năm 2025 trở lại đây.
select full_name, email
from customers
where full_name like '%Hoàng%'
  and join_date >= '2025-01-01';

--  - Câu 3: Hiển thị top 3 yêu cầu bồi thường (Claims) có số tiền được yêu cầu cao nhất, bỏ qua yêu cầu cao nhất (lấy từ vị trí số 2 đến số 4).
select * from Claims 
order by Claim_Amount desc
limit 3 offset 1;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)
-- Câu 1: Sử dụng JOIN để hiển thị: Tên khách hàng, Tên gói bảo hiểm, Ngày bắt đầu hợp đồng và Số tiền bồi thường (nếu có).
select ct.full_name,ip.package_name,p.start_date,c.claim_amount
from customers ct
join policies p on p.customer_id = ct.customer_id
join insurance_packages ip on ip.package_id = p.package_id
left join claims c on c.policy_id = p.policy_id;

-- Câu 2: Thống kê tổng số tiền bồi thường đã chi trả ('Approved') cho từng khách hàng. Chỉ hiện những người có tổng chi trả > 50.000.000 VNĐ.
select ct.full_name,sum(c.claim_amount) as total_money
from customers ct
join policies p on p.customer_id = ct.customer_id
join claims c on c.policy_id = p.policy_id
where c.status = 'Approved'
group by ct.full_name
having total_money > 50000000;

-- Câu 3: Tìm gói bảo hiểm có số lượng khách hàng đăng ký nhiều nhất.
select ip.package_id,ip.package_name,count(p.policy_id) as customer_count
from insurance_packages ip
join policies p on p.package_id = ip.package_id
group by ip.package_id, ip.package_name
order by customer_count desc
limit 1;


-- PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)
-- Câu 1: Tạo Composite Index tên idx_policy_status_date trên bảng Policies cho hai cột: status và start_date.
create index idx_policy_status_date
on policies(status, start_date);

-- Câu 2: Tạo một View tên vw_customer_summary hiển thị: Tên khách hàng, Số lượng hợp đồng đang sở hữu, và Tổng phí bảo hiểm định kỳ họ phải trả.
create view vw_customer_summary as 
select c.Full_Name, count(p.Customer_ID) as TotalCountPolicies, sum(ip.Base_Premium) as total_Insurance_package
from customers c 
left join policies p on p.Customer_ID = c.Customer_ID
left join insurance_packages ip on ip.Package_ID = p.Package_ID
group by c.Full_Name;
select * from vw_customer_summary;

-- PHẦN 5: TRIGGER (10 ĐIỂM)
-- - Câu 1: Viết Trigger trg_after_claim_approved. Khi một yêu cầu bồi thường chuyển trạng thái sang 'Approved', tự động thêm một dòng vào Claim_Processing_Log với nội dung 'Payment processed to customer'.
alter table claim_processing_log
add column log_id_int int auto_increment unique;


delimiter //
create trigger trg_after_claim_approved
after update on claims
for each row
begin
    if old.status <> 'Approved' and new.status = 'Approved' then
        insert into claim_processing_log
        (claim_id, action_detail, recorded_at, processor)
        values
        (new.claim_id,
         'payment processed to customer',
         current_timestamp,
         'system');
    end if;
end//
delimiter ;

insert into claims (claim_id, policy_id, claim_date, claim_amount, status)
values ('CLM999', 'POL102', '2025-02-01', 3000000, 'Pending');

select * from claims where claim_id = 'CLM999';

update claims
set status = 'Approved'
where claim_id = 'CLM999';

select *
from claim_processing_log
where claim_id = 'CLM999';


--  - Câu 2: Viết Trigger ngăn chặn việc xóa hợp đồng nếu trạng thái của hợp đồng đó đang là 'Active'.
delimiter //
create trigger trg_prevent_delete_active_policy
before delete on policies
for each row
begin
    if old.status = 'Active' then
        signal sqlstate '45000'
        set message_text = 'khong the xoa hop dong dang active';
    end if;
end//
delimiter ;

select policy_id, status
from policies
where policy_id = 'POL102';

delete from policies
where policy_id = 'POL102';

delete from policies
where policy_id = 'POL101';




-- PHẦN 6: STORED PROCEDURE (20 ĐIỂM)
--  - Câu 1: Viết Procedure sp_check_claim_limit nhận vào Mã yêu cầu bồi thường. Trả về tham số OUT message:
-- - 'Exceeded' nếu Số tiền yêu cầu > Hạn mức chi trả của gói bảo hiểm tương ứng.
--  - 'Valid' nếu Số tiền yêu cầu <= Hạn mức chi trả.
delimiter //
create procedure sp_check_claim_limit(in p_claim_id varchar(6),out message varchar(10))
begin
    declare claim_money decimal(12,2);
    declare max_limit decimal(12,2);
    select c.claim_amount, ip.max_limit
    into claim_money, max_limit
    from claims c
    join policies p on p.policy_id = c.policy_id
    join insurance_packages ip on ip.package_id = p.package_id
    where c.claim_id = p_claim_id;
    if claim_money > max_limit then
        set message = 'Exceeded';
    else
        set message = 'Valid';
    end if;
end//
delimiter ;
call sp_check_claim_limit('CLM901', @result);
select @result as result;

insert into claims
values ('CLM999', 'POL101', '2024-12-01', 600000000, 'Pending');

call sp_check_claim_limit('CLM999', @result);
select @result as result;


--   - Câu 2: Viết Procedure sp_cancel_policy để hủy một hợp đồng:
-- - Bắt đầu giao dịch (Transaction).
-- - Cập nhật trạng thái hợp đồng thành 'Cancelled'.
-- - Ghi log vào Claim_Processing_Log lý do 'Customer requested cancellation'.
-- - COMMIT nếu thành công, ROLLBACK nếu có lỗi xảy ra.
delimiter //
create procedure sp_cancel_policy(in p_policy_id varchar(6))
begin
    declare exit handler for sqlexception
    begin
        rollback;
    end;
    start transaction;
    update policies
    set status = 'Cancelled'
    where policy_id = p_policy_id;

    commit;
end//
delimiter ;


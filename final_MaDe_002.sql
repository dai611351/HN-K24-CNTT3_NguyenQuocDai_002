
 drop database if exists InsuranceDB;

create database InsuranceDB;
use InsuranceDB;

-- bang 1: CUSTOMERS

create table Customers (
    Customer_ID char(4) primary key,
    Full_Name varchar(100) not null,
    Phone_Number varchar(15) unique not null,
    Email varchar(100),
    Join_Date date default (current_date)
);

-- bang 2: INSURANCE_PACKAGES
create table Insurance_Packages (
    Package_ID char(5) primary key,
    Package_Name varchar(100) not null,
    Max_Limit bigint not null check (Max_Limit > 0),
    Base_Premium bigint not null
);
-- bang 3: POLICIES
create table Policies (
    Policy_ID char(6) primary key,
    Customer_ID char(4) not null,
    Package_ID char(5) not null,
    Start_Date date not null,
    End_Date date not null,
    status enum('Active','Expired','Cancelled'),
    foreign key  (Customer_ID) references Customers(Customer_ID),
    foreign key (Package_ID) references Insurance_Packages(Package_ID)
);

-- bang 4: CLAIMS
create table Claims (
    Claim_ID char(6) primary key,
    Policy_ID char(6) not null,
    Claim_Date date not null,
    Claim_Amount bigint not null check (Claim_Amount > 0),
    status enum('Pending','Approved','Rejected'),
    foreign key (Policy_ID) references Policies(Policy_ID)
);

-- bang 5: CLAIM_PROCESSING_LOG
create table Claim_Processing_Log (
    Log_ID char(4) PRIMARY KEY,
    Claim_ID char(6),
    Action_Detail varchar(255),
    Recorded_At datetime default current_timestamp,
    Processor varchar(50),
    foreign key  (Claim_ID) references Claims(Claim_ID)
);

insert into Customers values
('C001','Nguyen Hoang Long','0901112223','long.nh@gmail.com','2024-01-15'),
('C002','Tran Thi Kim Anh','0988877766','anh.tk@yahoo.com','2024-03-10'),
('C003','Le Hoang Nam','0903334445','nam.lh@outlook.com','2025-05-20'),
('C004','Pham Minh Duc','0355556667','duc.pm@gmail.com','2025-08-12'),
('C005','Hoang Thu Thao','0779998881','thao.ht@gmail.com','2026-01-01');

insert into Insurance_Packages values
('PKG01','Bảo hiểm Sức khỏe Gold',500000000,5000000),
('PKG02','Bảo hiểm Ô tô Liberty',1000000000,15000000),
('PKG03','Bảo hiểm Nhân thọ An Bình',2000000000,25000000),
('PKG04','Bảo hiểm Du lịch Quốc tế',100000000,1000000),
('PKG05','Bảo hiểm Tai nạn 24/7',200000000,2500000);

insert into Policies values
('POL101','C001','PKG01','2024-01-15','2025-01-15','Expired'),
('POL102','C002','PKG02','2024-03-10','2026-03-10','Active'),
('POL103','C003','PKG03','2025-05-20','2035-05-20','Active'),
('POL104','C004','PKG04','2025-08-12','2025-09-12','Expired'),
('POL105','C005','PKG01','2026-01-01','2027-01-01','Active');

insert into Claims values
('CLM901','POL102','2024-06-15',12000000,'Approved'),
('CLM902','POL103','2025-10-20',50000000,'Pending'),
('CLM903','POL101','2024-11-05',5500000,'Approved'),
('CLM904','POL105','2026-01-15',2000000,'Rejected'),
('CLM905','POL102','2025-02-10',120000000,'Approved');

insert into Claim_Processing_Log values
('L001','CLM901','Đã nhận hồ sơ hiện trường','2024-06-15 09:00','Admin_01'),
('L002','CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30','Admin_01'),
('L003','CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00','Admin_02'),
('L004','CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00','Admin_03'),
('L005','CLM905','Đã thanh toán qua chuyển khoản','2025-02-15 08:30','Accountant_01');

-- suaw xoas co ban
update Insurance_Packages
Set Base_Premium = Base_Premium * 1.15
where Max_Limit > 500000000;

delete FROM Claim_Processing_Log
where Recorded_At < '2025-06-20';

-- PHAN 2: queryy CO BAN

-- Câu 1: Liệt kê thông tin các hợp đồng có trạng thái 'Active' và có ngày kết thúc trong năm 2026.
 select * from Policies
where status='Active'
and year(end_date)=2026;

-- Câu 2: Lấy thông tin khách hàng (Họ tên, Email) có tên chứa chữ 'Hoàng' và tham gia bảo hiểm từ năm 2025 trở lại đây.
select full_Name, Email
from Customers
where full_Name LIKE '%Hoàng%'
AND YEAR(join_date)>=2025;

--   - Câu 3: Hiển thị top 3 yêu cầu bồi thường (Claims) có số tiền được yêu cầu cao nhất, bỏ qua yêu cầu cao nhất
-- (lấy từ vị trí số 2 đến số 4)

select claim_ID, claim_Amount
from Claims
order by Claim_Amount desc
Limit 3 offset 1;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO 

--   - Câu 1: Sử dụng JOIN để hiển thị: Tên khách hàng, Tên gói bảo hiểm, Ngày bắt đầu hợp đồng và Số tiền bồi thường (nếu có).
select c.Full_Name, ip.Package_Name, p.Start_Date, cl.Claim_Amount
from Policies p
join Customers c ON p.Customer_ID=c.Customer_ID
join Insurance_Packages ip ON p.Package_ID=ip.Package_ID
left join Claims cl ON p.Policy_ID=cl.Policy_ID;

--  - Câu 2: Thống kê tổng số tiền bồi thường đã chi trả ('Approved') cho từng khách hàng0
-- Chỉ hiện những người có tổng chi trả > 50.000.000 VNĐ.
select c.Full_Name, SUM(cl.Claim_Amount) as Total_Paid
from Claims cl
join Policies p on cl.Policy_ID= p.Policy_ID
join Customers c on c.Customer_ID = p.Customer_ID
where cl.status='Approved'
group by c.Customer_ID
having sum(cl.Claim_Amount)>5000000;

--   - Câu 3: Tìm gói bảo hiểm có số lượng khách hàng đăng ký nhiều nhất.
select Package_ID, COUNT(Package_ID) as Total
from Policies
group by Package_ID
order by Total DESC
limit 1;

-- PHAN 4: INDEX vs VIEW

-- câu 1: Tạo Composite Index tên idx_policy_status_date trên bảng Policies cho hai cột: status và start_date.
Create index idx_policy_status_date
on Policies (status, Start_Date);

--   - Câu 2: Tạo một View tên vw_customer_summary hiển thị: Tên khách hàng, Số lượng hợp đồng đang sở hữu, 
-- và Tổng phí bảo hiểm định kỳ họ phải trả.
create view vw_customer_summary as
select c.Full_Name,
       count(p.Policy_ID) AS Total_Policies,
       sum(ip.Base_Premium) AS Total_Premium
from Customers c
left join Policies p on c.Customer_ID=p.Customer_ID
left join Insurance_Packages ip on p.Package_ID=ip.Package_ID
group by c.Customer_ID;

-- PHAN 5: TRIGGER

DELIMITER //
CREATE TRIGGER trg_prevent_delete_active
BEFORE DELETE ON Policies
FOR EACH ROW
BEGIN
    IF OLD.Status='Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Cannot delete an active policy.';
    END IF;
END //
DELIMITER ;



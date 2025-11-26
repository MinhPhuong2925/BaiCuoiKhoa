create database NguyenMinhPhuong ;

--PHAN 1:MOT TA CAU TRUC CAC BANG--
CREATE TABLE Customer (
                          customer_id VARCHAR(5) PRIMARY KEY ,
                          customer_full_name VARCHAR(100) NOT NULL,
                          customer_email VARCHAR(100) NOT NULL UNIQUE ,
                          customer_phone VARCHAR(15) NOT NULL ,
                          customer_address VARCHAR(255) NOT NULL
);

CREATE TABLE Room (
                      room_id VARCHAR(5) PRIMARY KEY ,
                      room_type VARCHAR(50) NOT NULL ,
                      room_price DECIMAL(10,2) NOT NULL ,
                      room_status VARCHAR(20) NOT NULL CHECK ( room_status IN ('Available','Booked' )),
                      room_area INT NOT NULL
);

CREATE TABLE Booking (
                         booking_id SERIAL PRIMARY KEY  ,
                         customer_id VARCHAR(5) NOT NULL REFERENCES  Customer(customer_id),
                         room_id VARCHAR(5) NOT NULL REFERENCES Room(room_id),
                         check_in_date DATE NOT NULL ,
                         check_out_date DATE NOT NULL ,
                         total_amount DECIMAL(10,2)
);

CREATE TABLE Payment (
                         payment_id SERIAL PRIMARY KEY ,
                         booking_id INT NOT NULL REFERENCES Booking(booking_id),
                         payment_method VARCHAR(50) NOT NULL ,
                         payment_date DATE NOT NULL ,
                         payment_amount DECIMAL(10,2) NOT NULL
);

--2 CHEN DU LIEU--

INSERT INTO Customer(CUSTOMER_ID, CUSTOMER_FULL_NAME, CUSTOMER_EMAIL, CUSTOMER_PHONE, CUSTOMER_ADDRESS)
VALUES ('C001','Nguyen Anh Tu','tu.nguyen@example.com', '0912345678','Hanoi, Vietnam'),
       ('C002','Tran Thi Mai','mai.tran@example.com', '0923456789','Ho Chi Minh, Vietnam'),
       ('C003','Le Minh Hoang','hoang.le@example.com', '0934567890','Danang, Vietnam'),
       ('C004','Pham Hoang Nam','nam.pham@example.com', '0945678901','Hue, Vietnam'),
       ('C005','Vu Minh Thu','thu.vu@example.com', '0956789012','Hai Phong, Vietnam');

INSERT INTO Room(room_id, room_type, room_price, room_status, room_area)
VALUES ('R001','Single','100.0','Available','25'),
       ('R002','Double','150.0','Booked','40'),
       ('R003','Suite','250.0','Available','60'),
       ('R004','Suite','120.0','Booked','30'),
       ('R005','Double','160.0','Available','35');

INSERT INTO Booking (booking_id, customer_id,room_id, check_in_date, check_out_date, total_amount)
VALUES ('1','C001','R001','2025-03-01','2025-03-05','400.0'),
       ('2','C002','R002','2025-03-02','2025-03-06','600.0'),
       ('3','C003','R003','2025-03-03','2025-03-07','1000.0'),
       ('4','C004','R004','2025-03-04','2025-03-08','480.0'),
       ('5','C005','R005','2025-03-05','2025-03-09','800.0');

INSERT INTO Payment(payment_id, booking_id, payment_method, payment_date, payment_amount)
VALUES ('1','1','Cash','2025-03-05','400.0' ),
       ('2','2','Credit Card','2025-03-06','600.0' ),
       ('3','3','Bank Transfer','2025-03-07','1000.0' ),
       ('4','4','Cash','2025-03-08','480.0' ),
       ('5','5','Credit Card','2025-03-09','800.0' );

UPDATE Booking
SET total_amount = Room. room_price * (Booking.check_out_date - Booking.check_in_date)
FROM Room
WHERE Booking.room_id = Room.room_id
AND Room.room_status = 'Booked'
AND Booking.check_in_date < CURRENT_DATE
;

DELETE FROM Payment
WHERE payment_method = 'Cash'
AND payment_amount < 500.0;

--PHAN 2:TRUY VAN DU LIEU--
--5. (3 điểm) Lấy thông tin khách hàng gồm mã khách hàng, họ tên, email, số điện thoại và địa chỉ được sắp xếp theo họ tên khách hàng tăng dần.--
SELECT
    customer_id,
    customer_full_name,
    customer_email,
    customer_phone,
    customer_address
FROM Customer
ORDER BY customer_full_name ASC;

--6. (3 điểm) Lấy thông tin các phòng khách sạn gồm mã phòng, loại phòng, giá phòng và diện tích phòng, sắp xếp theo giá phòng giảm dần.--
SELECT room_id,
       room_type,
       room_price,
       room_area
FROM Room
ORDER BY room_price DESC ;

--7. (3 điểm) Lấy thông tin khách hàng và phòng khách sạn đã đặt, gồm mã khách hàng, họ tên khách hàng, mã phòng, ngày nhận phòng và ngày trả phòng.--
SELECT Customer.customer_id,
       Customer.customer_full_name,
       Booking.room_id,
       Booking.check_in_date,
       Booking.check_out_date
FROM
    Customer
JOIN Booking ON Customer.customer_id= Booking.customer_id ;

-- 8. Lấy danh sách khách hàng và tổng tiền đã thanh toán khi đặt phòng, gồm mã khách hàng, họ tên khách hàng, phương thức thanh toán và số tiền thanh toán, sắp xếp theo số tiền thanh toán giảm dần.
SELECT Customer.customer_id,
       Customer.customer_full_name,
       Payment.payment_method,
       Payment.payment_amount
FROM Customer
JOIN  Booking ON Customer.customer_id = Booking.customer_id
JOIN  Payment ON Booking.booking_id = Payment.booking_id
ORDER BY Payment.payment_amount DESC;

--9.Lấy thông tin khách hàng từ vị trí thứ 2 đến thứ 4 trong bảng Customer được sắp xếp theo tên khách hàng.--
SELECT  Customer.customer_id,
        Customer.customer_full_name,
        Customer.customer_email,
        Customer.customer_phone,
        Customer.customer_address
FROM Customer
ORDER BY customer_full_name ASC
OFFSET  1
LIMIT 3;


--10.Lấy danh sách khách hàng đã đặt ít nhất 2 phòng và có tổng số tiền thanh toán trên 1000, gồm mã khách hàng, họ tên khách hàng và số lượng phòng đã đặt.--
SELECT Customer.customer_id,
       Customer.customer_full_name,
       count(Booking.booking_id),
       SUM(Payment.payment_amount)
FROM Customer
JOIN Booking ON Customer.customer_id = Booking.customer_id
JOIN Payment ON Booking.booking_id = Payment.booking_id
GROUP BY Customer.customer_id, Customer.customer_full_name
HAVING count(Booking.booking_id) >= 2
       AND SUM(Payment.payment_amount) > 1000;

--11. Lấy danh sách các phòng có tổng số tiền thanh toán dưới 1000 và có ít nhất 3 khách hàng đặt, gồm mã phòng, loại phòng, giá phòng và tổng số tiền thanh toán.--
SELECT Room.room_id,
       Room.room_type,
       Room.room_price,
       SUM(Payment.payment_amount)
FROM Room
    JOIN Booking ON Booking.room_id = Room.room_id
    JOIN Payment ON Booking.booking_id = Payment.booking_id
GROUP BY Room.room_id,Room.room_type,Room.room_price
HAVING count(Booking.customer_id) >= 3
   AND SUM(Payment.payment_amount) < 1000;

--12.Lấy danh sách các khách hàng có tổng số tiền thanh toán lớn hơn 1000, gồm mã khách hàng, họ tên khách hàng, mã phòng, tổng số tiền thanh toán.
SELECT Customer.customer_id,
       Customer.customer_full_name,
       Room.room_id,
       SUM(Payment.payment_amount)
FROM Room, Customer
         JOIN Booking ON Customer.customer_id = Booking.customer_id
         JOIN Payment ON Booking.booking_id = Payment.booking_id
GROUP BY Customer.customer_id, Customer.customer_full_name,Room.room_id
HAVING SUM(Payment.payment_amount) > 1000;

--13. Lấy danh sách các khách hàng Mmã KH, Họ tên, Email, SĐT) có họ tên chứa chữ "Minh" hoặc địa chỉ (address) ở "Hanoi". Sắp xếp kết quả theo họ tên tăng dần.--
SELECT Customer.customer_id,
       Customer.customer_full_name,
       Customer.customer_email,
       Customer.customer_phone
FROM Customer
WHERE customer_full_name LIKE '%Minh%'
OR customer_address ILIKE '%Hanoi%'
ORDER BY customer_full_name ASC;

--14. Lấy danh sách tất cả các phòng (Mã phòng, Loại phòng, Giá), sắp xếp theo giá phòng giảm dần. Hiển thị 5 phòng tiếp theo sau 5 phòng đầu tiên (tức là lấy kết quả của trang thứ 2, biết mỗi trang có 5 phòng).--
SELECT Room.room_id,
       Room.room_type,
       Room.room_price
FROM Room
ORDER BY room_price DESC
OFFSET 5
LIMIT 5;
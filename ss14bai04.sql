CREATE DATABASE PaymentClinic;
USE PaymentClinic;

CREATE TABLE BenhNhan (
    MaBN VARCHAR(10) PRIMARY KEY,
    HoTen VARCHAR(100),
    SoDuVi DECIMAL(12,2),
    CongNo DECIMAL(12,2)
);

INSERT INTO BenhNhan VALUES
('BN001', 'Nguyen Van A', 1000000, 500000),
('BN002', 'Tran Thi B', 50000, 300000);

DELIMITER $$

CREATE PROCEDURE ThanhToanVienPhi (
    IN p_MaBN VARCHAR(10),
    IN p_SoTien DECIMAL(12,2),
    OUT p_ThongBao VARCHAR(200)
)
BEGIN

    DECLARE v_SoDu DECIMAL(12,2);
    DECLARE v_CongNo DECIMAL(12,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_ThongBao = 'Lỗi hệ thống: Giao dịch đã bị hủy';
    END;

    START TRANSACTION;

    IF p_SoTien <= 0 THEN

        ROLLBACK;

        SET p_ThongBao = 'Lỗi: Số tiền thanh toán phải lớn hơn 0';

    ELSE

        SELECT SoDuVi, CongNo
        INTO v_SoDu, v_CongNo
        FROM BenhNhan
        WHERE MaBN = p_MaBN;

        IF v_SoDu < p_SoTien THEN

            ROLLBACK;

            SET p_ThongBao = 'Lỗi: Số dư ví không đủ';

        ELSE

            UPDATE BenhNhan
            SET SoDuVi = SoDuVi - p_SoTien
            WHERE MaBN = p_MaBN;

            UPDATE BenhNhan
            SET CongNo = CongNo - p_SoTien
            WHERE MaBN = p_MaBN;

            COMMIT;

            SET p_ThongBao = 'Thanh toán thành công';

        END IF;

    END IF;

END $$

DELIMITER ;

CALL ThanhToanVienPhi(
    'BN001',
    200000,
    @ThongBao1
);

SELECT @ThongBao1;

SELECT * FROM BenhNhan;

CALL ThanhToanVienPhi(
    'BN002',
    100000,
    @ThongBao2
);

SELECT @ThongBao2;

SELECT * FROM BenhNhan;

CALL ThanhToanVienPhi(
    'BN001',
    -50000,
    @ThongBao3
);

SELECT @ThongBao3;

SELECT * FROM BenhNhan;
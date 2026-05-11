USE RikkeiClinicDB;

CALL PayHospitalFee(1, 500000);

SELECT balance FROM Wallets WHERE patient_id = 1;
SELECT total_due FROM Patient_Invoices WHERE patient_id = 1;

DROP PROCEDURE IF EXISTS PayHospitalFee;

DELIMITER //

CREATE PROCEDURE PayHospitalFee(IN p_patient_id INT, IN p_amount DECIMAL(18,2))
BEGIN
    DECLARE v_network_error INT DEFAULT 1; 

    START TRANSACTION;

    UPDATE Wallets SET balance = balance - p_amount WHERE patient_id = p_patient_id;

    IF v_network_error = 1 THEN
        ROLLBACK;
        SELECT 'Thất bại: Cúp điện đột ngột! Đã hoàn tác tiền về ví.' AS Status_Message;
    ELSE
        UPDATE Patient_Invoices SET total_due = total_due - p_amount WHERE patient_id = p_patient_id;
        
        COMMIT;
        SELECT 'Thành công: Đã thanh toán viện phí và trừ công nợ!' AS Status_Message;
    END IF;

END //

DELIMITER ;
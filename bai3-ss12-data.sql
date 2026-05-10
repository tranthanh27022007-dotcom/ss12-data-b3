DELIMITER //
CREATE TRIGGER trg_MedicinePriceAudit
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';
    END IF;
    IF OLD.price <> NEW.price THEN
        -- Trường hợp tăng giá
        IF NEW.price > OLD.price THEN

            INSERT INTO Price_Changes_Log
            (
                medicine_id,
                old_price,
                new_price,
                change_type,
                difference_amount
            )
            VALUES
            (
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'TANG GIA',
                NEW.price - OLD.price
            );

        -- Trường hợp giảm giá
        ELSEIF NEW.price < OLD.price THEN

            INSERT INTO Price_Changes_Log
            (
                medicine_id,
                old_price,
                new_price,
                change_type,
                difference_amount
            )
            VALUES
            (
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'GIAM GIA',
                OLD.price - NEW.price
            );
        eND IF;
    END IF;
END //
DELIMITER ;
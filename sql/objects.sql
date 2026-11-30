-- View: books that are currently on loan
CREATE VIEW books_on_loan AS
SELECT b.title, b.genre, l.loan_date
FROM books b
JOIN loans l ON l.book_id = b.book_id
WHERE l.return_date IS NULL;

-- Index on the foreign key used in joins with loans
CREATE INDEX idx_loans_book_id ON loans(book_id);

-- Function: late fee, 50 tenge per overdue day
CREATE OR REPLACE FUNCTION calc_fine(p_loan_id INT) RETURNS NUMERIC AS $$
DECLARE
    v_due DATE;
    v_ret DATE;
    v_days INT;
BEGIN
    SELECT due_date, COALESCE(return_date, CURRENT_DATE)
    INTO v_due, v_ret
    FROM loans WHERE loan_id = p_loan_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Loan % not found', p_loan_id;
    END IF;

    v_days := GREATEST(v_ret - v_due, 0);
    RETURN v_days * 50;
END;
$$ LANGUAGE plpgsql;

-- Trigger function: create a fine when a book is returned late
CREATE OR REPLACE FUNCTION trg_create_fine() RETURNS TRIGGER AS $$
BEGIN
    IF OLD.return_date IS NULL
       AND NEW.return_date IS NOT NULL
       AND NEW.return_date > NEW.due_date
       AND NOT EXISTS (SELECT 1 FROM fines WHERE loan_id = NEW.loan_id)
    THEN
        INSERT INTO fines (loan_id, amount, paid)
        VALUES (NEW.loan_id, calc_fine(NEW.loan_id), false);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER loans_late_return_fine
AFTER UPDATE OF return_date ON loans
FOR EACH ROW EXECUTE FUNCTION trg_create_fine();

-- ====================================================================
-- Mess Finder database - Alerts (complaints and notifications)
-- Merged: complaints + notifications -> alerts
-- ====================================================================
USE mess_finder;

-- --------------------------------------------------------------------
-- alerts: Complaints filed by users and notifications shown to users
-- --------------------------------------------------------------------
CREATE TABLE alerts (
    alert_id        INT NOT NULL AUTO_INCREMENT,
    alert_type      ENUM('complaint','notification') NOT NULL,
    user_id         INT NOT NULL,  -- complainant (complaint) or recipient (notification)
    against_user_id INT,           -- target user (complaint)
    mess_id         INT,           -- target mess (complaint)
    subject         VARCHAR(150),  -- complaint subject
    body            TEXT NOT NULL, -- complaint description or notification message
    status          ENUM('open','in_review','resolved','dismissed'),  -- complaint status
    admin_note      VARCHAR(255),
    is_read         BOOLEAN NOT NULL DEFAULT 0,  -- notification read state
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at     TIMESTAMP,

    CONSTRAINT pk_alerts PRIMARY KEY (alert_id),
    KEY idx_alerts_user_type_read (user_id, alert_type, is_read, created_at),
    CONSTRAINT fk_alerts_user FOREIGN KEY (user_id)
        REFERENCES users (user_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT fk_alerts_against_user FOREIGN KEY (against_user_id)
        REFERENCES users (user_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT fk_alerts_mess FOREIGN KEY (mess_id)
        REFERENCES messes (mess_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT chk_alert_complaint CHECK (
        alert_type = 'notification' OR (
            subject IS NOT NULL AND status IS NOT NULL AND
            (against_user_id IS NOT NULL OR mess_id IS NOT NULL) AND
            (against_user_id IS NULL OR against_user_id <> user_id) AND
            ((status IN ('resolved','dismissed')) = (resolved_at IS NOT NULL))
        )
    )
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = 'Complaints and user notifications';

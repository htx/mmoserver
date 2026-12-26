-- Mails take times after 19 January 2038: both functions took the seconds since 1970 as a signed 32-bit number.
--
-- Safe to run twice. Nothing has to be restarted.
USE swganh;

DELIMITER $$

DROP FUNCTION IF EXISTS `sf_MailCreate` $$
/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER' */ $$
CREATE FUNCTION `sf_MailCreate`(fromName CHAR(255),toId BIGINT(20),subjectStr char(255),msgText TEXT,attachments BLOB,attDataSize INT,sendTime BIGINT(20) UNSIGNED) RETURNS int(11) SQL SECURITY INVOKER
BEGIN
        
        INSERT INTO chat_mail VALUES (NULL,fromName,toId,subjectStr,msgText,0,sendTime,attachments,attDataSize);

        RETURN(LAST_INSERT_ID());
END $$
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DROP FUNCTION IF EXISTS `sf_TradeMail` $$
/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_TradeMail`(line BIGINT(20) UNSIGNED, receiver BIGINT(20) UNSIGNED, from_name CHAR(255), subject_text CHAR(255), mail_text TEXT, attachments BLOB, attachments_size INT, sent_at BIGINT(20) UNSIGNED) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- Puts a mail about a line of the trade log into the receiver's mailbox, unless he
-- has got it already: it is taken out of trade_mails in the same transaction.
--
-- Returns the mail's id, or 0 if none was due.
--

  DELETE FROM trade_mails WHERE log_id = line AND receiver_id = receiver;
  IF ROW_COUNT() <> 1 THEN
    RETURN 0;
  END IF;

  RETURN sf_MailCreate(from_name, receiver, subject_text, mail_text, attachments, attachments_size, sent_at);

END $$
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

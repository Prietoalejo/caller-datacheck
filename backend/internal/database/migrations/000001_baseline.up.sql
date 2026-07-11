
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
DROP TABLE IF EXISTS `bot_scripts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bot_scripts` (
  `script_id` int NOT NULL AUTO_INCREMENT,
  `step_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `template_text` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `version` int DEFAULT '1',
  `is_active` tinyint(1) DEFAULT '1',
  PRIMARY KEY (`script_id`),
  KEY `idx_script_step` (`step_name`,`is_active`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `call_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `call_batches` (
  `batch_id` int NOT NULL AUTO_INCREMENT,
  `practice_id` int DEFAULT NULL,
  `batch_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_calls` int DEFAULT '0',
  `pending_calls` int DEFAULT '0',
  `completed_calls` int DEFAULT '0',
  `verified_calls` int DEFAULT '0',
  `failed_calls` int DEFAULT '0',
  `batch_status` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'CREATED',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`batch_id`),
  KEY `practice_id` (`practice_id`),
  CONSTRAINT `call_batches_ibfk_1` FOREIGN KEY (`practice_id`) REFERENCES `practices` (`practice_id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `call_interactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `call_interactions` (
  `queue_id` int NOT NULL AUTO_INCREMENT,
  `batch_id` int DEFAULT NULL,
  `target_version_id` int NOT NULL,
  `external_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone_to_call` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contact_name` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `call_reason` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `task_context` json DEFAULT NULL,
  `status` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT 'PENDING',
  `queue_status` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'PENDING',
  `priority` int DEFAULT '5',
  `next_attempt_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `retry_count` int DEFAULT '0',
  `twilio_sid` json DEFAULT NULL,
  `otp_code` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `call_outcome` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `generated_link_url` text COLLATE utf8mb4_unicode_ci,
  `security_audit_log` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`queue_id`),
  KEY `target_version_id` (`target_version_id`),
  KEY `idx_dispatch` (`status`,`next_attempt_at`,`priority` DESC),
  KEY `idx_queue_processing` (`batch_id`,`queue_status`,`priority` DESC),
  CONSTRAINT `call_interactions_ibfk_1` FOREIGN KEY (`target_version_id`) REFERENCES `patient_versions` (`record_id`),
  CONSTRAINT `call_interactions_ibfk_2` FOREIGN KEY (`batch_id`) REFERENCES `call_batches` (`batch_id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `clients`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clients` (
  `client_id` int NOT NULL AUTO_INCREMENT,
  `client_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `external_client_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`client_id`),
  UNIQUE KEY `external_client_id` (`external_client_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `patient_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `patient_versions` (
  `record_id` int NOT NULL AUTO_INCREMENT,
  `practice_id` int DEFAULT NULL,
  `source_ingest_id` int DEFAULT NULL,
  `external_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `data_payload` json DEFAULT NULL,
  `data_hash` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_current` tinyint(1) DEFAULT '1',
  `valid_from` datetime DEFAULT CURRENT_TIMESTAMP,
  `valid_to` datetime DEFAULT NULL,
  PRIMARY KEY (`record_id`),
  KEY `idx_patient_lookup` (`external_id`,`is_current`),
  KEY `practice_id` (`practice_id`),
  CONSTRAINT `patient_versions_ibfk_1` FOREIGN KEY (`practice_id`) REFERENCES `practices` (`practice_id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `practices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `practices` (
  `practice_id` int NOT NULL AUTO_INCREMENT,
  `client_id` int NOT NULL,
  `practice_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `external_practice_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`practice_id`),
  UNIQUE KEY `external_practice_id` (`external_practice_id`),
  KEY `client_id` (`client_id`),
  CONSTRAINT `practices_ibfk_1` FOREIGN KEY (`client_id`) REFERENCES `clients` (`client_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `raw_api_ingest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `raw_api_ingest` (
  `ingest_id` int NOT NULL AUTO_INCREMENT,
  `practice_id` int DEFAULT NULL,
  `endpoint_source` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'getByPatient',
  `raw_payload` longtext COLLATE utf8mb4_unicode_ci,
  `payload_hash` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ingested_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `is_processed` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`ingest_id`),
  UNIQUE KEY `uk_payload_hash` (`payload_hash`),
  KEY `practice_id` (`practice_id`),
  CONSTRAINT `raw_api_ingest_ibfk_1` FOREIGN KEY (`practice_id`) REFERENCES `practices` (`practice_id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `raw_api_ingest_archive`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `raw_api_ingest_archive` (
  `ingest_id` int NOT NULL AUTO_INCREMENT,
  `practice_id` int DEFAULT NULL,
  `endpoint_source` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'getByPatient',
  `raw_payload` longtext COLLATE utf8mb4_unicode_ci,
  `payload_hash` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ingested_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `is_processed` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`ingest_id`),
  UNIQUE KEY `uk_payload_hash` (`payload_hash`),
  KEY `practice_id` (`practice_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('admin','operator') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'operator',
  `first_name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `last_name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT '1',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `verification_attempts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `verification_attempts` (
  `attempt_id` int NOT NULL AUTO_INCREMENT,
  `call_interaction_id` int DEFAULT NULL,
  `question_key` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `factor_weight` decimal(3,2) DEFAULT NULL,
  `user_response` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `was_correct` tinyint(1) DEFAULT NULL,
  `question_index` int DEFAULT '0',
  `attempted_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`attempt_id`),
  KEY `call_interaction_id` (`call_interaction_id`),
  CONSTRAINT `verification_attempts_ibfk_1` FOREIGN KEY (`call_interaction_id`) REFERENCES `call_interactions` (`queue_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `verification_challenges`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `verification_challenges` (
  `challenge_id` int NOT NULL AUTO_INCREMENT,
  `question_key` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `source_json_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `distractor_logic` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `difficulty_level` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sequence_order` int DEFAULT NULL,
  PRIMARY KEY (`challenge_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;


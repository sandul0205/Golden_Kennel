-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jul 10, 2025 at 08:06 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `golden_kennel`
--

-- --------------------------------------------------------

--
-- Table structure for table `activities`
--

CREATE TABLE `activities` (
  `activityId` int(11) NOT NULL,
  `petId` int(11) DEFAULT NULL,
  `activityType` enum('play','exercise','walk','sleep') NOT NULL,
  `duration` int(11) DEFAULT NULL,
  `date` date DEFAULT curdate()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `activities`
--

INSERT INTO `activities` (`activityId`, `petId`, `activityType`, `duration`, `date`) VALUES
(30, 16, 'play', 10, '2025-06-19'),
(31, 16, 'walk', 15, '2025-06-19'),
(32, 16, 'sleep', 30, '2025-06-19'),
(33, 21, 'play', 10, '2025-06-19'),
(34, 21, 'exercise', 15, '2025-06-19'),
(35, 21, 'walk', 25, '2025-06-19'),
(36, 21, 'sleep', 20, '2025-06-19'),
(37, 24, 'play', 10, '2025-06-27'),
(38, 24, 'exercise', 10, '2025-06-27'),
(39, 26, 'play', 10, '2025-07-07'),
(40, 26, 'walk', 50, '2025-07-07'),
(41, 26, 'exercise', 40, '2025-07-07'),
(42, 26, 'sleep', 30, '2025-07-07'),
(43, 26, 'play', 10, '2025-07-08'),
(44, 26, 'walk', 10, '2025-07-08'),
(45, 27, 'play', 10, '2025-07-08'),
(46, 27, 'sleep', 10, '2025-07-08'),
(47, 27, 'play', 10, '2025-07-09'),
(48, 27, 'play', 10, '2025-07-09'),
(49, 27, 'walk', 10, '2025-07-09'),
(50, 27, 'walk', 10, '2025-07-09'),
(51, 27, 'exercise', 10, '2025-07-09'),
(52, 27, 'play', 50, '2025-07-10'),
(53, 27, 'exercise', 10, '2025-07-10'),
(54, 27, 'sleep', 10, '2025-07-10'),
(55, 27, 'play', 10, '2025-07-10'),
(56, 27, 'exercise', 2, '2025-07-10'),
(57, 27, 'play', 10, '2025-07-10'),
(58, 27, 'walk', 10, '2025-07-10');

-- --------------------------------------------------------

--
-- Table structure for table `appointments`
--

CREATE TABLE `appointments` (
  `appointmentId` int(11) NOT NULL,
  `petId` int(11) NOT NULL,
  `service` varchar(100) NOT NULL,
  `serviceType` varchar(50) NOT NULL DEFAULT '',
  `preferred_date` date NOT NULL,
  `preferred_time` time NOT NULL,
  `notes` text DEFAULT NULL,
  `status` enum('Pending','Confirmed','Completed','Cancelled') NOT NULL DEFAULT 'Pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `appointments`
--

INSERT INTO `appointments` (`appointmentId`, `petId`, `service`, `serviceType`, `preferred_date`, `preferred_time`, `notes`, `status`, `created_at`, `updated_at`) VALUES
(11, 16, 'Pet Gym', 'Active Pup', '2025-06-25', '09:40:00', 'Kk', '', '2025-06-19 04:10:19', '2025-06-19 04:11:08'),
(12, 21, 'Vet', 'Vaccination', '2025-06-25', '14:52:00', NULL, '', '2025-06-19 04:22:18', '2025-07-10 11:42:51'),
(13, 24, 'Pet Gym', 'Active Pup', '2025-06-28', '17:08:00', 'kk', 'Pending', '2025-06-27 11:38:57', '2025-06-27 11:38:57'),
(14, 26, 'Pet Grooming', 'Full Groom', '2025-07-10', '13:40:00', NULL, 'Pending', '2025-07-07 04:10:23', '2025-07-07 04:10:23'),
(15, 26, 'Vet', 'Vaccination', '2025-07-16', '09:20:00', NULL, 'Pending', '2025-07-07 04:10:47', '2025-07-10 11:42:59'),
(16, 27, 'Vaccination', 'Vaccination', '2025-07-08', '23:37:00', 'kk', 'Pending', '2025-07-08 18:08:02', '2025-07-08 18:08:02'),
(17, 27, 'Pet Grooming', 'Full Groom', '2025-07-09', '23:40:00', 'kk', '', '2025-07-08 18:10:39', '2025-07-10 11:42:43'),
(18, 27, 'Vet', 'Vaccination', '2025-07-24', '00:23:00', NULL, '', '2025-07-09 18:53:33', '2025-07-10 14:24:09'),
(19, 27, 'Pet Breeding', 'Standard', '2025-07-12', '14:00:00', NULL, 'Pending', '2025-07-10 14:15:39', '2025-07-10 14:15:39'),
(20, 28, 'Pet Gym', 'Fitness Starter', '2025-07-16', '14:30:00', '', 'Pending', '2025-07-10 14:58:58', '2025-07-10 14:58:58'),
(21, 28, 'Pet Day Care', '', '2025-07-12', '20:40:00', '', 'Pending', '2025-07-10 15:10:55', '2025-07-10 15:10:55'),
(22, 28, 'Pet Day Care', 'Full-Day', '2025-07-18', '20:42:00', '', 'Pending', '2025-07-10 15:13:07', '2025-07-10 15:13:07'),
(23, 28, 'Pet Grooming', 'Full Grooming', '2025-07-18', '20:45:00', '', 'Pending', '2025-07-10 15:14:39', '2025-07-10 15:14:39'),
(24, 28, 'Pet Gym', 'Fitness Starter', '2025-07-26', '20:51:00', '', 'Pending', '2025-07-10 15:16:13', '2025-07-10 15:16:13'),
(25, 28, 'Pet Breeding', 'Standard', '2025-07-18', '20:47:00', '', 'Pending', '2025-07-10 15:17:52', '2025-07-10 15:17:52'),
(26, 28, 'Vet Services', 'General Check-up', '2025-08-08', '21:48:00', '', 'Pending', '2025-07-10 15:18:59', '2025-07-10 15:18:59'),
(27, 28, 'Pet Day Care', 'Half-Day', '2025-07-18', '20:57:00', '', 'Pending', '2025-07-10 15:26:52', '2025-07-10 15:26:52'),
(28, 28, 'Pet Grooming', 'Full Grooming', '2025-07-15', '14:00:00', '', 'Pending', '2025-07-10 15:39:26', '2025-07-10 15:39:26');

-- --------------------------------------------------------

--
-- Table structure for table `cart_items`
--

CREATE TABLE `cart_items` (
  `cart_item_id` int(11) NOT NULL,
  `pet_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `added_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cart_items`
--

INSERT INTO `cart_items` (`cart_item_id`, `pet_id`, `product_id`, `quantity`, `added_at`, `updated_at`) VALUES
(41, 21, 19, 2, '2025-06-19 09:52:24', '2025-06-19 09:52:24'),
(42, 21, 22, 1, '2025-06-19 09:52:31', '2025-06-19 09:52:31'),
(45, 24, 26, 1, '2025-06-27 17:06:11', '2025-06-27 17:06:11'),
(49, 26, 21, 2, '2025-07-08 22:43:29', '2025-07-08 22:43:29'),
(52, 27, 21, 2, '2025-07-10 13:31:09', '2025-07-10 22:25:57'),
(53, 27, 22, 2, '2025-07-10 15:40:32', '2025-07-10 15:40:32'),
(54, 27, 24, 2, '2025-07-10 16:31:35', '2025-07-10 16:31:35');

-- --------------------------------------------------------

--
-- Table structure for table `costs`
--

CREATE TABLE `costs` (
  `costId` int(11) NOT NULL,
  `petId` int(11) DEFAULT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `cost` decimal(10,2) DEFAULT NULL,
  `date` date DEFAULT curdate()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `costs`
--

INSERT INTO `costs` (`costId`, `petId`, `reason`, `cost`, `date`) VALUES
(8, 21, 'Vaccine', 2000.00, '2025-06-19'),
(9, 21, 'Breeding', 2000.00, '2025-06-19'),
(10, 24, 'vaccine', 20.00, '2025-06-27'),
(11, 26, 'Vaccine', 50.00, '2025-07-07'),
(12, 26, 'Food', 500.00, '2025-07-07'),
(13, 26, 'Grooming', 2000.00, '2025-07-05'),
(14, 27, 'Vaccine', 4000.00, '2025-07-07'),
(15, 27, 'Food', 500.00, '2025-07-10');

-- --------------------------------------------------------

--
-- Table structure for table `dietplan`
--

CREATE TABLE `dietplan` (
  `dietId` int(11) NOT NULL,
  `petId` int(11) DEFAULT NULL,
  `foodList` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `dietplan`
--

INSERT INTO `dietplan` (`dietId`, `petId`, `foodList`) VALUES
(6, NULL, 'kkkk'),
(7, NULL, 'kkkkk'),
(8, NULL, 'llll'),
(14, 26, 'Monday\n• Dry kibble (8 AM)\n• Wet pâté (6 PM)\n\nTuesday\n• Dry kibble + a teaspoon of boiled chicken (8 AM)\n• Tuna-flavored pâté (6 PM)\n\nWednesday\n• Grain-free dry kibble (8 AM)\n• Salmon pâté (6 PM)\n\nThursday\n• Dry kibble (8 AM)\n• Cooked turkey & liver pâté (6 PM)\n\nFriday\n• Dry kibble + a sprinkle of freeze-dried fish treat (8 AM)\n• Beef pâté (6 PM)\n\nSaturday\n• Dry kibble (8 AM)\n• Chicken broth with a spoonful of pâté (6 PM)\n\nSunday\n• Dry kibble (8 AM)\n• Wet pâté (6 PM)'),
(18, 27, 'Muscle-Building Plan\nFood List:\n\nLean ground beef (120 g)\n\nScrambled eggs (2 whole eggs + 2 whites)\n\nSweet potato mash (½ cup)\n\nGreek yogurt (½ cup)\n\nPeanut butter (1 tsp)'),
(19, 27, 'Sensitive Stomach Plan\nFood List:\n\nBoiled turkey (100 g)\n\nPumpkin puree (¼ cup)\n\nOatmeal (¼ cup)\n\nGreen beans (30 g)\n\nProbiotic supplement (as directed)');

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `notificationId` int(11) NOT NULL,
  `petId` int(11) NOT NULL,
  `message` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `checked` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`notificationId`, `petId`, `message`, `created_at`, `checked`) VALUES
(3, 16, 'Your appointment has been rejected. Note: fff', '2025-06-19 04:11:08', 1),
(4, 26, 'Your order for product 19 qty 1 has been placed.', '2025-07-08 17:12:29', 0),
(5, 26, 'Added to cart: product 21 (qty 2).', '2025-07-08 17:13:29', 0),
(6, 26, 'Your order #18 has been accepted.', '2025-07-08 17:14:21', 0),
(7, 26, 'Appointment #15 rescheduled to 2025-07-16 09:20:00.', '2025-07-08 17:15:13', 0),
(8, 26, 'Your profile information was updated.', '2025-07-08 17:15:45', 0),
(9, 27, 'Your order for product 19 qty 1 has been placed.', '2025-07-08 17:42:38', 1),
(10, 27, 'Reminder set for 2025-07-08 at 23:13.', '2025-07-08 17:43:12', 1),
(11, 27, 'Reminder (#10) rescheduled.', '2025-07-08 17:43:18', 1),
(12, 27, 'Reminder (#10) cancelled.', '2025-07-08 17:43:20', 1),
(13, 27, 'New vet visit recorded for 2025-07-08.', '2025-07-08 17:44:32', 1),
(14, 27, 'Your order #19 has been accepted.', '2025-07-08 17:44:44', 1),
(15, 27, 'Added to cart: product 21 (qty 1).', '2025-07-08 17:52:50', 1),
(16, 27, 'Your checkout of 1 items was successful.', '2025-07-08 17:52:58', 1),
(17, 27, 'Reminder set for 2025-07-08 at 23:23.', '2025-07-08 17:53:47', 1),
(18, 27, 'Reminder (#11) rescheduled.', '2025-07-08 17:53:54', 1),
(19, 27, 'Reminder (#11) cancelled.', '2025-07-08 17:53:55', 1),
(20, 27, 'Your profile information was updated.', '2025-07-08 18:00:48', 1),
(21, 27, 'Appointment for 2025-07-08 at 23:37 created.', '2025-07-08 18:08:02', 1),
(22, 27, 'Appointment for 2025-07-09 at 23:40 created.', '2025-07-08 18:10:39', 1),
(23, 27, 'Reminder set for 2025-07-09 at 13:18.', '2025-07-09 16:48:46', 1),
(24, 27, 'Reminder set for 2025-07-09 at 23:40.', '2025-07-09 18:10:51', 1),
(25, 27, 'Appointment for 2025-07-24 at 00:23 created.', '2025-07-09 18:53:33', 1),
(26, 27, 'Your profile information was updated.', '2025-07-09 19:04:35', 1),
(27, 27, 'Your profile information was updated.', '2025-07-09 19:33:30', 1),
(28, 27, 'Your profile information was updated.', '2025-07-09 19:38:02', 1),
(29, 27, 'Your profile picture was updated.', '2025-07-09 19:38:16', 1),
(30, 27, 'Your profile information was updated.', '2025-07-09 19:45:13', 1),
(31, 27, 'Your profile information was updated.', '2025-07-09 19:46:45', 1),
(32, 27, 'Your diet plan (#15) was deleted.', '2025-07-09 19:57:12', 1),
(33, 27, 'Added to cart: product 22 (qty 1).', '2025-07-09 19:59:52', 1),
(34, 27, 'Your profile information was updated.', '2025-07-09 20:09:54', 1),
(35, 27, 'Updated cart: product 22 now qty 2.', '2025-07-10 06:46:39', 1),
(36, 27, 'Your checkout of 1 items was successful.', '2025-07-10 06:46:46', 1),
(37, 27, 'Added to cart: product 21 (qty 1).', '2025-07-10 08:01:09', 1),
(38, 27, 'A new diet plan has been created for you.', '2025-07-10 08:18:15', 1),
(39, 27, 'Your profile information was updated.', '2025-07-10 09:03:59', 1),
(40, 27, 'Your profile information was updated.', '2025-07-10 09:08:19', 1),
(41, 27, 'A new diet plan has been created for you.', '2025-07-10 09:50:23', 1),
(42, 27, 'Your diet plan (#16) was deleted.', '2025-07-10 09:50:28', 1),
(43, 27, 'A new diet plan has been created for you.', '2025-07-10 09:50:56', 1),
(44, 27, 'Your diet plan (#17) was deleted.', '2025-07-10 09:51:02', 1),
(45, 27, 'A new diet plan has been created for you.', '2025-07-10 09:51:14', 1),
(46, 27, 'New vet visit recorded for 2025-07-02.', '2025-07-10 09:52:56', 0),
(47, 27, 'New vet visit recorded for 2025-07-02.', '2025-07-10 09:52:57', 0),
(48, 27, 'New vet visit recorded for 2025-07-04.', '2025-07-10 09:53:49', 1),
(49, 27, 'New vet visit recorded for 2025-07-05.', '2025-07-10 10:02:22', 1),
(50, 27, 'Added to cart: product 22 (qty 2).', '2025-07-10 10:10:32', 1),
(51, 28, 'Reminder set for 2025-07-10 at 16:21.', '2025-07-10 10:51:34', 1),
(52, 27, 'Added to cart: product 24 (qty 2).', '2025-07-10 11:01:35', 1),
(53, 26, 'Your appointment has been approved. Note: approved', '2025-07-10 11:42:31', 0),
(54, 27, 'Your appointment has been approved. Note: approved', '2025-07-10 11:42:43', 1),
(55, 21, 'Your appointment has been approved. Note: approved', '2025-07-10 11:42:51', 0),
(56, 26, 'Your appointment has been pending. Note: pending', '2025-07-10 11:42:59', 0),
(57, 27, 'Your order #20 has been accepted.', '2025-07-10 11:44:52', 1),
(58, 27, 'Appointment for 2025-07-12 at 14:00 created.', '2025-07-10 14:15:39', 1),
(59, 27, 'Your appointment has been approved. Note: #15.Your Vet Visit Appointment has approved!', '2025-07-10 14:24:09', 1),
(60, 27, 'Your profile information was updated.', '2025-07-10 14:31:01', 1),
(61, 28, 'Appointment for Pet Day Care on 2025-07-12 at 20:40 booked successfully.', '2025-07-10 15:10:55', 1),
(62, 28, 'Day Care booked: Full-Day on 2025-07-18 at 20:42.', '2025-07-10 15:13:07', 1),
(63, 28, 'Grooming (Full Grooming) booked on 2025-07-18 at 20:45.', '2025-07-10 15:14:39', 1),
(64, 28, 'Gym session (Fitness Starter) booked for 2025-07-26 at 20:51.', '2025-07-10 15:16:13', 1),
(65, 28, 'Breeding package (Standard) scheduled on 2025-07-18 at 20:47.', '2025-07-10 15:17:52', 1),
(66, 28, 'Vet service (General Check-up) booked on 2025-08-08 at 21:48.', '2025-07-10 15:18:59', 1),
(67, 28, 'Order confirmed: 1 x Cat Tuna Delight at LKR 1620.00 each.', '2025-07-10 15:21:54', 1),
(68, 28, 'Order confirmed: 1 x Cat Tuna Delight at LKR 1620.00 each.', '2025-07-10 15:21:58', 1),
(69, 28, 'Order placed for 4 items totaling LKR 9050.00.', '2025-07-10 15:23:19', 1),
(70, 28, 'Day Care booked: Half-Day on 2025-07-18 at 20:57.', '2025-07-10 15:26:52', 1),
(71, 28, 'Grooming (Full Grooming) booked on 2025-07-15 at 14:00.', '2025-07-10 15:39:26', 1),
(72, 27, 'Updated cart: product 21 now qty 2.', '2025-07-10 16:55:57', 0);

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `order_id` int(11) NOT NULL,
  `pet_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `price_at_sale` decimal(10,2) NOT NULL,
  `order_date` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`order_id`, `pet_id`, `product_id`, `quantity`, `price_at_sale`, `order_date`) VALUES
(21, 27, 22, 2, 3040.00, '2025-07-10 12:16:46'),
(22, 28, 19, 1, 1620.00, '2025-07-10 20:49:38'),
(23, 28, 19, 1, 1620.00, '2025-07-10 20:51:54'),
(24, 28, 19, 1, 1620.00, '2025-07-10 20:51:58'),
(25, 28, 21, 2, 675.00, '2025-07-10 20:53:19'),
(26, 28, 22, 1, 3040.00, '2025-07-10 20:53:19'),
(27, 28, 22, 1, 3040.00, '2025-07-10 20:53:19'),
(28, 28, 19, 1, 1620.00, '2025-07-10 20:53:19');

-- --------------------------------------------------------

--
-- Table structure for table `pet`
--

CREATE TABLE `pet` (
  `petId` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `age` int(11) DEFAULT NULL,
  `breed` varchar(100) DEFAULT NULL,
  `gender` enum('Male','Female','Other') DEFAULT NULL,
  `type` varchar(50) DEFAULT NULL,
  `ownerName` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `suitableWeight` decimal(5,2) DEFAULT NULL,
  `profilePic` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pet`
--

INSERT INTO `pet` (`petId`, `name`, `age`, `breed`, `gender`, `type`, `ownerName`, `email`, `password`, `phone`, `suitableWeight`, `profilePic`) VALUES
(16, 'Jimmy', 22, 'Labrador', 'Male', 'Dog', 'Kaveen', 'kd@gmail.com', '$2b$10$PwQ4t72cBn3Nva54.M5bRu6wtsFu131z5HiKrIiborqt0ehmqCbWq', '0772107989', 0.00, NULL),
(21, 'Puncha', 8, 'Percian', 'Male', 'Cat', 'Sandul Dulhan', 'sandul@gmail.com', '$2b$10$nscigiE4ABQ3bq3oO4Xu9eOjVjqzjNuKBwZOXMwSw9hFDb/6G83Gy', '0718819658', 0.00, NULL),
(24, 'Thiwanka', 22, 'kk', 'Female', 'Hamster', 'thiwanka', 'thiwanka@gmail.com', '$2b$10$gJqXllBFi976Vo85UW.enu3oJ3sw8wrLWduypGjs/6FaP27J9V4.S', '0718819658', 0.00, NULL),
(26, 'Rubby', 5, 'Lionshepherd', 'Male', 'Dog', 'Mishara Dahamini', 'dahamini@gmail.com', '$2b$10$7uQw9eGzR5XyUZ6EObaaKuNnf9Lr6CEXAMPLEHASHxyz1234567890', '0711819658', 0.00, NULL),
(27, 'Kitty', 5, 'percian', 'Male', 'Cat', 'User One', 'petowner1@gmail.com', '$2b$10$2Adp.omoFgxIkt0aadm81.66zvch4k2Iz9Y8uHHBLatJJcO7iu2WC', '0718819658', 6.00, 'http://localhost:3000/uploads/27-1752089896644'),
(28, 'Bruno', 5, 'LionShepert', 'Male', 'Dog', 'Mishara Dharmarathne', 'mishara@gmail.com', '$2b$10$FcCW/cBdwh12BWvrekzwxubWdSjh7UCKozkCXUgdEwlCb6zRt4L7u', '0773030382', 0.00, NULL),
(29, 'Tommy', 5, 'jermern', 'Male', 'Dog', 'Tharun Rashmin', 'tharun@gmail.com', '$2b$10$aCKCG8exKmXsbqcmFbtQe.DPx.eqmYt4UQ0PWQo7Dfs0OPjbpRkiO', '0773030322', 0.00, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `reviews`
--

CREATE TABLE `reviews` (
  `reviewId` int(11) NOT NULL,
  `petId` int(11) NOT NULL,
  `rating` tinyint(3) UNSIGNED NOT NULL,
  `comment` text NOT NULL,
  `service` varchar(50) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sales`
--

CREATE TABLE `sales` (
  `saleId` int(11) NOT NULL,
  `petId` int(11) DEFAULT NULL,
  `productId` int(11) DEFAULT NULL,
  `qty` int(11) DEFAULT 1,
  `cost` decimal(10,2) DEFAULT NULL,
  `date` date DEFAULT curdate()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `sales`
--

INSERT INTO `sales` (`saleId`, `petId`, `productId`, `qty`, `cost`, `date`) VALUES
(1, 26, 19, 3, 4860.00, '2025-07-07'),
(2, 26, 21, 1, 675.00, '2025-07-08'),
(3, 26, 22, 1, 3040.00, '2025-07-08'),
(4, 26, 21, 1, 675.00, '2025-07-08'),
(5, 26, 19, 1, 1620.00, '2025-07-08'),
(6, 26, 19, 2, 3240.00, '2025-07-08'),
(7, 26, 19, 2, 3240.00, '2025-07-08'),
(8, 26, 19, 1, 1620.00, '2025-07-08'),
(9, 26, 19, 1, 1620.00, '2025-07-08'),
(10, 27, 19, 1, 1620.00, '2025-07-08'),
(11, 27, 21, 1, 675.00, '2025-07-08');

-- --------------------------------------------------------

--
-- Table structure for table `store`
--

CREATE TABLE `store` (
  `productId` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `qty` int(11) DEFAULT 0,
  `price` decimal(10,2) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `discount` int(11) DEFAULT 0,
  `petType` varchar(50) DEFAULT 'allPets'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `store`
--

INSERT INTO `store` (`productId`, `name`, `qty`, `price`, `description`, `image`, `discount`, `petType`) VALUES
(19, 'Cat Tuna Delight', 27, 1800.00, 'Tasty tuna mix for cats. Omega-rich.', 'http://localhost:3000/uploads/undefined-1751993399992.png', 10, 'Cat'),
(21, 'Dog Chew Toy - Bone Shape', 99, 750.00, 'Durable rubber toy for chewing. Helps clean teeth.', 'http://localhost:3000/uploads/undefined-1750232983315.png', 10, 'Dog'),
(22, 'Cat Scratching Post', 15, 3200.00, 'Tall scratching post with sisal rope.', 'http://localhost:3000/uploads/undefined-1750233032146.png', 5, 'Cat'),
(23, 'Bird Seed Mix', 25, 950.00, 'Mixed seeds for parrots and small birds.', 'http://localhost:3000/uploads/undefined-1750233081759.png', 0, 'Bird'),
(24, 'Pet Shampoo - Aloe Vera', 15, 1200.00, 'Soothing shampoo for dogs & cats.', 'http://localhost:3000/uploads/undefined-1750233326770.jpg', 10, 'Dog'),
(25, 'Puppy Training Pads (50 pcs)', 10, 1200.00, 'Super absorbent training pads.', 'http://localhost:3000/uploads/undefined-1750233193689.png', 5, 'Dog'),
(26, 'Dog Leash - Nylon (1.2m)', 40, 950.00, 'Strong leash for daily walks. Comes in multiple colors.', 'http://localhost:3000/uploads/undefined-1750233243665.png', 0, 'Dog'),
(27, 'Cat Litter - Lavender Scented (5kg)', 22, 1600.00, 'Clumping litter with pleasant lavender scent.', 'http://localhost:3000/uploads/undefined-1750233462036.png', 5, 'Cat'),
(28, 'Fish Flakes Food (500g)', 1, 650.00, 'Nutrient-rich flakes for aquarium fish.', 'http://localhost:3000/uploads/undefined-1750233597386.png', 0, 'Fish'),
(29, 'Pet Nail Clipper', 50, 600.00, 'Safe clipper for cats and dogs', 'http://localhost:3000/uploads/undefined-1750233700115.png', 5, 'Cat'),
(30, 'Dog Bed', 35, 4500.00, 'Soft and washable dog bed for medium breeds.', 'http://localhost:3000/uploads/undefined-1750233837072.png', 10, 'Dog'),
(31, 'Cat Collsr With Bell', 35, 550.00, 'Adjustable collar with cute bell', 'http://localhost:3000/uploads/undefined-1750233932257.png', 0, 'Cat'),
(32, 'Hamster Cage with Wheel', 20, 6800.00, '2-level cage with running wheel and bottle.', 'http://localhost:3000/uploads/undefined-1750234086054.png', 15, 'Rabbit');

-- --------------------------------------------------------

--
-- Table structure for table `todoreminder`
--

CREATE TABLE `todoreminder` (
  `reminderId` int(11) NOT NULL,
  `petId` int(11) NOT NULL,
  `reason` varchar(255) NOT NULL,
  `reminderDate` date NOT NULL,
  `reminderTime` time NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `todoreminder`
--

INSERT INTO `todoreminder` (`reminderId`, `petId`, `reason`, `reminderDate`, `reminderTime`) VALUES
(5, 16, 'Wash', '2025-06-19', '16:39:00'),
(6, 21, 'Vet Visit', '2025-06-25', '14:51:00'),
(7, 24, 'vaccine', '2025-06-27', '17:06:00'),
(8, 26, 'Bathe', '2025-07-07', '12:33:00'),
(9, 26, 'Exercise', '2025-07-07', '16:34:00'),
(12, 27, 'Vaccine', '2025-07-09', '13:18:00'),
(13, 27, 'Food', '2025-07-09', '23:40:00'),
(14, 28, 'Exercise', '2025-07-10', '16:21:00');

-- --------------------------------------------------------

--
-- Table structure for table `vaccine`
--

CREATE TABLE `vaccine` (
  `vaccineId` int(11) NOT NULL,
  `petId` int(11) DEFAULT NULL,
  `vaccineName` varchar(100) NOT NULL,
  `date` date DEFAULT curdate(),
  `description` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `vetvisit`
--

CREATE TABLE `vetvisit` (
  `visitId` int(11) NOT NULL,
  `petId` int(11) DEFAULT NULL,
  `visitedReason` varchar(255) DEFAULT NULL,
  `nextVisitDate` date DEFAULT NULL,
  `nextVisitReason` varchar(255) DEFAULT NULL,
  `nextVaccineDate` date DEFAULT NULL,
  `nextVaccineName` varchar(100) DEFAULT NULL,
  `currentWeight` decimal(5,2) DEFAULT NULL,
  `date` date DEFAULT curdate()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `vetvisit`
--

INSERT INTO `vetvisit` (`visitId`, `petId`, `visitedReason`, `nextVisitDate`, `nextVisitReason`, `nextVaccineDate`, `nextVaccineName`, `currentWeight`, `date`) VALUES
(4, 16, 'vaccine', '2025-06-25', 'Vaccine', '2025-06-25', 'Vacci2', 5.00, '0000-00-00'),
(5, 21, 'Vaccine', '2025-06-25', 'Vaccine', '2025-06-25', 'Vacci2', 5.00, '0000-00-00'),
(6, 21, 'Breeding', '2025-06-19', 'Vaccine', '2025-06-19', 'Vacci1', 6.00, '2025-06-11'),
(7, 21, 'Vaccine', '2025-06-26', 'Vaccine', '2025-06-26', 'Vacci 2', 8.00, '2025-06-19'),
(8, 21, 'Vaccine', '2025-06-26', 'Vaccine', '2025-06-26', 'Vacci 2', 8.00, '2025-06-19'),
(9, 21, 'Vaccine', '2025-06-26', 'Vaccine', '2025-06-26', 'Vacci2', 5.00, '2025-06-19'),
(10, 21, 'Vaccine', '2025-06-26', 'Vaccine', '2025-06-26', 'Vacci2', 8.00, '2025-06-19'),
(11, 21, 'Vaccine', '2025-06-26', 'Vaccine', '2025-06-26', 'Vaccin2', 8.00, '2025-06-19'),
(12, 21, 'Routine dental cleaning', '2025-07-19', 'Dental check-up', '2025-07-19', 'Rabies Booster', 12.30, '2025-06-19'),
(13, 21, 'Vaccine', '2025-06-26', 'Vaccine', '2025-06-26', 'Vaccine2', 8.00, '2025-06-19'),
(14, 21, 'Vaccine', '2025-06-26', 'Vaccine', '2025-06-26', 'Vaccin2', 8.00, '2025-06-19'),
(28, 26, 'Vaccine 02', '2025-07-22', 'Vaccine 03', '2025-07-23', 'Vaccine 03', 6.00, '2025-07-08'),
(29, 27, 'Vaccine 01', '2025-07-15', 'Vaccine 02', '2025-07-15', 'Vaccine 02', 5.00, '2025-07-08'),
(30, 27, 'Grooming', '2025-07-11', 'Vaccine', '2025-07-11', 'Vaccine 01', 5.00, '2025-07-02'),
(31, 27, 'Grooming', '2025-07-11', 'Vaccine', '2025-07-11', 'Vaccine 01', 5.00, '2025-07-02'),
(32, 27, 'Bath', '2025-07-11', 'Vaccine ', '2025-07-11', 'Vaccine 01', 5.00, '2025-07-04'),
(33, 27, 'Grooming', '2025-07-11', 'Vaccine ', '2025-07-11', 'Vaccine 01', 7.00, '2025-07-05');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `activities`
--
ALTER TABLE `activities`
  ADD PRIMARY KEY (`activityId`),
  ADD KEY `petId` (`petId`);

--
-- Indexes for table `appointments`
--
ALTER TABLE `appointments`
  ADD PRIMARY KEY (`appointmentId`),
  ADD KEY `petId` (`petId`);

--
-- Indexes for table `cart_items`
--
ALTER TABLE `cart_items`
  ADD PRIMARY KEY (`cart_item_id`),
  ADD KEY `fk_cartitems_user` (`pet_id`),
  ADD KEY `fk_cartitems_product` (`product_id`);

--
-- Indexes for table `costs`
--
ALTER TABLE `costs`
  ADD PRIMARY KEY (`costId`),
  ADD KEY `petId` (`petId`);

--
-- Indexes for table `dietplan`
--
ALTER TABLE `dietplan`
  ADD PRIMARY KEY (`dietId`),
  ADD KEY `petId` (`petId`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`notificationId`),
  ADD KEY `petId` (`petId`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `fk_orders_pet` (`pet_id`),
  ADD KEY `fk_orders_product` (`product_id`);

--
-- Indexes for table `pet`
--
ALTER TABLE `pet`
  ADD PRIMARY KEY (`petId`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`reviewId`),
  ADD KEY `idx_pet` (`petId`);

--
-- Indexes for table `sales`
--
ALTER TABLE `sales`
  ADD PRIMARY KEY (`saleId`),
  ADD KEY `petId` (`petId`),
  ADD KEY `productId` (`productId`);

--
-- Indexes for table `store`
--
ALTER TABLE `store`
  ADD PRIMARY KEY (`productId`);

--
-- Indexes for table `todoreminder`
--
ALTER TABLE `todoreminder`
  ADD PRIMARY KEY (`reminderId`),
  ADD KEY `idx_todoreminder_petId` (`petId`);

--
-- Indexes for table `vaccine`
--
ALTER TABLE `vaccine`
  ADD PRIMARY KEY (`vaccineId`),
  ADD KEY `petId` (`petId`);

--
-- Indexes for table `vetvisit`
--
ALTER TABLE `vetvisit`
  ADD PRIMARY KEY (`visitId`),
  ADD KEY `petId` (`petId`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `activities`
--
ALTER TABLE `activities`
  MODIFY `activityId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=59;

--
-- AUTO_INCREMENT for table `appointments`
--
ALTER TABLE `appointments`
  MODIFY `appointmentId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT for table `cart_items`
--
ALTER TABLE `cart_items`
  MODIFY `cart_item_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=59;

--
-- AUTO_INCREMENT for table `costs`
--
ALTER TABLE `costs`
  MODIFY `costId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `dietplan`
--
ALTER TABLE `dietplan`
  MODIFY `dietId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `notificationId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=73;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT for table `pet`
--
ALTER TABLE `pet`
  MODIFY `petId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=30;

--
-- AUTO_INCREMENT for table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `reviewId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `sales`
--
ALTER TABLE `sales`
  MODIFY `saleId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `store`
--
ALTER TABLE `store`
  MODIFY `productId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=34;

--
-- AUTO_INCREMENT for table `todoreminder`
--
ALTER TABLE `todoreminder`
  MODIFY `reminderId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT for table `vaccine`
--
ALTER TABLE `vaccine`
  MODIFY `vaccineId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `vetvisit`
--
ALTER TABLE `vetvisit`
  MODIFY `visitId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=34;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `activities`
--
ALTER TABLE `activities`
  ADD CONSTRAINT `activities_ibfk_1` FOREIGN KEY (`petId`) REFERENCES `pet` (`petId`) ON DELETE CASCADE;

--
-- Constraints for table `appointments`
--
ALTER TABLE `appointments`
  ADD CONSTRAINT `appointments_ibfk_1` FOREIGN KEY (`petId`) REFERENCES `pet` (`petId`);

--
-- Constraints for table `cart_items`
--
ALTER TABLE `cart_items`
  ADD CONSTRAINT `fk_cartitems_product` FOREIGN KEY (`product_id`) REFERENCES `store` (`productId`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cartitems_user` FOREIGN KEY (`pet_id`) REFERENCES `pet` (`petId`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `costs`
--
ALTER TABLE `costs`
  ADD CONSTRAINT `costs_ibfk_1` FOREIGN KEY (`petId`) REFERENCES `pet` (`petId`) ON DELETE CASCADE;

--
-- Constraints for table `dietplan`
--
ALTER TABLE `dietplan`
  ADD CONSTRAINT `dietplan_ibfk_1` FOREIGN KEY (`petId`) REFERENCES `pet` (`petId`) ON DELETE CASCADE;

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`petId`) REFERENCES `pet` (`petId`);

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `fk_orders_pet` FOREIGN KEY (`pet_id`) REFERENCES `pet` (`petId`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_orders_product` FOREIGN KEY (`product_id`) REFERENCES `store` (`productId`) ON UPDATE CASCADE;

--
-- Constraints for table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `fk_reviews_pet` FOREIGN KEY (`petId`) REFERENCES `pet` (`petId`) ON DELETE CASCADE;

--
-- Constraints for table `sales`
--
ALTER TABLE `sales`
  ADD CONSTRAINT `sales_ibfk_1` FOREIGN KEY (`petId`) REFERENCES `pet` (`petId`) ON DELETE CASCADE,
  ADD CONSTRAINT `sales_ibfk_2` FOREIGN KEY (`productId`) REFERENCES `store` (`productId`) ON DELETE SET NULL;

--
-- Constraints for table `todoreminder`
--
ALTER TABLE `todoreminder`
  ADD CONSTRAINT `fk_todoreminder_pet` FOREIGN KEY (`petId`) REFERENCES `pet` (`petId`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `vaccine`
--
ALTER TABLE `vaccine`
  ADD CONSTRAINT `vaccine_ibfk_1` FOREIGN KEY (`petId`) REFERENCES `pet` (`petId`) ON DELETE CASCADE;

--
-- Constraints for table `vetvisit`
--
ALTER TABLE `vetvisit`
  ADD CONSTRAINT `vetvisit_ibfk_1` FOREIGN KEY (`petId`) REFERENCES `pet` (`petId`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

CREATE DATABASE IF NOT EXISTS srinutechguru_ecommerce;
USE srinutechguru_ecommerce;

CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  price DECIMAL(10,2) NOT NULL
);

INSERT INTO products (name, price) VALUES
  ('AWS Solutions Architect & DevOps Bootcamp', 4999.00),
  ('Kubernetes CKA/CKAD/CKS Hands-On Lab Pack', 3499.00),
  ('Terraform & GitOps ArgoCD Masterclass', 2999.00);

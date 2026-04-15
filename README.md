# Spring PetClinic deployment with Vagrant

This project demonstrates local deployment of the **Spring PetClinic** application using **Vagrant** and the **libvirt/KVM**.

The environment consists of two virtual machines:

- **APP_VM** — runs the Spring PetClinic application
- **DB_VM** — runs the MySQL database

## Project structure

- `Vagrantfile` — infrastructure definition for both virtual machines
- `app_provision.sh` — provisioning script for the application VM
- `db_provision.sh` — provisioning script for the database VM
- `README.md` — project documentation

## Infrastructure

### APP_VM
- OS: Ubuntu 22.04
- Private IP: `192.168.56.10`
- Exposed application port: `8080`

### DB_VM
- OS: Ubuntu 22.04
- Private IP: `192.168.56.11`
- MySQL port: `3306`

## Database configuration

The database VM is configured to:

- install MySQL
- bind MySQL to the private Vagrant network
- create a non-root user for the application
- create a dedicated database for PetClinic
- allow access only from the Vagrant private subnet

Environment variables used:

- `DB_USER`
- `DB_PASS`
- `DB_NAME`

## Application configuration

The application VM is configured to:

- install Java and Git
- create a non-root user for running the application
- clone the Spring PetClinic repository
- build the project using Maven Wrapper
- copy the generated `.jar` file into the application directory
- run the application as a `systemd` service

The application runs with the MySQL profile.

## How to run

Export the required environment variables on the host machine:

```bash
export DB_USER=petclinic
export DB_PASS=petclinicpass
export DB_NAME=petclinic

Start the environment:

`vagrant up --provider=libvirt`

If the VMs already exist and you need to rerun provisioning:

`vagrant provision`
Access

After successful deployment, the application is available at:

http://localhost:8080
http://192.168.56.10:8080

## Author

Morphes

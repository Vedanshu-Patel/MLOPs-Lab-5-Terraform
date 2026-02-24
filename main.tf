provider "google" {
    project = "terraform-lab-488318" 
    region  = "us-east1"
    zone    = "us-east1-d"
}

resource "google_compute_instance" "vm_instance" {
    name         = "terraform-vm-lab-5"
    machine_type = "e2-micro"
    zone         = "us-east1-d"
    description  = "Development VM created by Vedanshu"

    labels = {
        environment = "development"
        owner = "vedanshu"
        team        = "labs"
        managed-by  = "vedanshu"
    }

    boot_disk {
        initialize_params {
            image = "debian-cloud/debian-11"
            size = 23
        }
    }

    network_interface {
        network = "default"
        access_config {
            nat_ip = google_compute_address.static_ip.address
        }
    }
}

resource "google_compute_address" "static_ip" {
    name   = "terraform-vm-ip"
    region = "us-east1"
    description = "Static external IP reserved for terraform-vm-lab-5"
}

resource "google_compute_firewall" "allow_ssh_http" {
    name    = "allow-ssh-http"
    network = "default"

    allow {
        protocol = "tcp"
        ports    = ["22", "443", "80"]
    }

    target_tags   = ["web-server"]
    source_ranges = ["0.0.0.0/0"]
}


resource "google_storage_bucket" "terraform-lab-bucket" {
    name          = "terraform-bucket-lab-5"
    location      = "us-east1"
    force_destroy = true

    labels = {
        environment = "development"
        managed-by  = "vedanshu"
        owner       = "vedanshu"
    }
}

resource "google_storage_bucket" "terraform-lab-bucket-2" {
    name          = "terraform-bucket-lab-5-backup"  # must be globally unique
    location      = "us-east1"
    force_destroy = true
}
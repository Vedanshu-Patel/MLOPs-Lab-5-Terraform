# Terraform Beginner Lab (GCP Version)

## Objective
Learn the fundamentals of Terraform by creating, managing, and destroying a simple GCP infrastructure resource. By the end of this lab, students will:

- Understand the purpose of Terraform.
- Install and configure Terraform.
- Write and apply a basic Terraform configuration.
- Use Terraform commands to manage infrastructure.
- You can follow along step by step, or you can just run the commands using the code in `main.tf`.
- The video for the lab can be found [here](). # need to add a video link

## Prerequisites
- A GCP account with billing enabled.
- Google Cloud CLI installed and configured.
- A project set up in GCP with a linked billing account.
- Terraform installed on your local machine (https://developer.hashicorp.com/terraform/tutorials/gcp-get-started/install-cli).

### Create a Service Account and Key

1. Open the GCP Console.
2. Navigate to **IAM & Admin > Service Accounts**.
3. Click **Create Service Account**.
4. Enter a name (e.g., `terraform-service-account`).
5. Assign the `Editor` role for simplicity (or specific roles as required).
6. Click **Create and Continue**.
7. Generate and download the JSON key file.

### Set the environment variables

1. Open a terminal or command prompt.
2. Run the following command to set the `GOOGLE_APPLICATION_CREDENTIALS` environment variable:

    **macOS/Linux:**
    ```bash
    export GOOGLE_APPLICATION_CREDENTIALS="/path/to/your-key-file.json"
    ```

    **Windows (PowerShell):**
    ```powershell
    $env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\to\your-key-file.json"
    ```

    Replace the path with the actual path to your key file. This will only work for the current session. If you want to set this variable permanently, you will have to set the environment variable in your system's environment variables, based on the OS you are using.

## Part 1: Setting up Terraform

1. Verify Terraform is installed on your local machine:

    **macOS/Linux:**
    ```bash
    terraform --version
    ```

    **Windows (PowerShell):**
    ```powershell
    .\terraform.exe --version
    ```

2. Create a directory for your Terraform files:
    ```bash
    mkdir terraform-lab-gcp
    cd terraform-lab-gcp
    ```

3. Create a file named `main.tf` and add the following code:
    ```hcl
    provider "google" {
        project = "ProjectID"  # Add your project ID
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
            owner       = "vedanshu"
            team        = "labs"
            managed-by  = "vedanshu"
        }

        boot_disk {
            initialize_params {
                image = "debian-cloud/debian-11"
                size  = 23
            }
        }

        network_interface {
            network = "default"
            access_config {
                nat_ip = google_compute_address.static_ip.address
            }
        }

        tags = ["web-server"]
    }

    resource "google_compute_address" "static_ip" {
        name        = "terraform-vm-ip"
        region      = "us-east1"
        description = "Static external IP reserved for terraform-vm-lab-5"
    }

    resource "google_compute_firewall" "allow_ssh_http" {
        name    = "allow-ssh-http"
        network = "default"

        allow {
            protocol = "tcp"
            ports    = ["22", "80", "443"]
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
    ```

    The `provider` block configures the Google Cloud provider, specifying the project, region, and zone. The `resource` blocks create the following:

    - A VM instance (`e2-micro`) in `us-east1-d` with a 23 GB boot disk, labels, and a static external IP.
    - A static external IP address reserved for the VM.
    - A firewall rule allowing SSH (port 22), HTTP (port 80), and HTTPS (port 443) traffic to instances tagged `web-server`.
    - A Cloud Storage bucket in `us-east1`.

4. Initialize Terraform:

    **macOS/Linux:**
    ```bash
    terraform init
    ```

    **Windows (PowerShell):**
    ```powershell
    .\terraform.exe init
    ```

    On initialization, Terraform will download the required providers and plugins.

## Part 2: Applying the Terraform Configuration

1. **Plan the infrastructure**: Review the changes that Terraform will make to your infrastructure.

    **macOS/Linux:**
    ```bash
    terraform plan
    ```

    **Windows (PowerShell):**
    ```powershell
    .\terraform.exe plan
    ```

2. **Apply the infrastructure**: Apply the changes to your infrastructure.

    **macOS/Linux:**
    ```bash
    terraform apply
    ```

    **Windows (PowerShell):**
    ```powershell
    .\terraform.exe apply
    ```

    Confirm by typing `yes` at the prompt. You can also use the `-auto-approve` flag to automatically approve the changes.

3. **View the changes in the GCP Console**: Check the following sections to confirm resources were created:
    - **Compute Engine > VM Instances** — verify `terraform-vm-lab-5`
    - **VPC Network > Firewall** — verify `allow-ssh-http`
    - **VPC Network > IP Addresses** — verify `terraform-vm-ip`
    - **Cloud Storage > Buckets** — verify `terraform-bucket-lab-5`

## Part 3: Modifying Resources

You can modify any resource in the configuration file and apply the changes using the `terraform apply` command.

1. **Modify the VM instance**: Update labels, machine type, or disk size as needed. For example, to change the disk size:
    ```hcl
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
            size = 30    # Updated disk size
        }
    }

    network_interface {
        network = "default"
        access_config {
            nat_ip = google_compute_address.static_ip.address
        }
    }
}
    ```

2. **Apply the changes**:

    **macOS/Linux:**
    ```bash
    terraform apply
    ```

    **Windows (PowerShell):**
    ```powershell
    .\terraform.exe apply
    ```

3. **View the changes in the GCP Console**: Check the **Compute Engine** section and confirm the updated configuration.

## Part 4: Adding More Resources

You can add additional resources to `main.tf` and apply the changes. For example, to add a second storage bucket:

```hcl
resource "google_storage_bucket" "terraform-lab-bucket-2" {
    name          = "terraform-bucket-lab-5-backup"  # must be globally unique
    location      = "us-east1"
    force_destroy = true
}
```

Apply the changes:

**macOS/Linux:**
```bash
terraform apply
```

**Windows (PowerShell):**
```powershell
.\terraform.exe apply
```

**View the changes in the GCP Console**: Check the **Cloud Storage** section and confirm that the new bucket was created.

## Part 5: Destroying Resources

1. **Use the `terraform destroy` command**: Destroy the resources that Terraform created.

    **macOS/Linux:**
    ```bash
    terraform destroy
    ```

    **Windows (PowerShell):**
    ```powershell
    .\terraform.exe destroy
    ```

    Confirm by typing `yes` at the prompt.

2. **View the changes in the GCP Console**: Check the resources in the GCP Console and confirm that they were destroyed.

3. **Destroy using the config file**: Another way to destroy a resource is to remove it from the configuration file and then run `terraform apply`. Terraform will detect the changes and destroy the resource. Use `terraform plan` to preview the changes.

## Part 6: Understanding Different Terraform Files

1. **State file**:
    Terraform uses state files to keep track of the resources it manages. The state file is created when you run `terraform apply` and contains information about the resources Terraform manages.

    The state file `terraform.tfstate` is a JSON file that contains the current state of the resources Terraform manages.

    State files are critical for tracking changes; ensure they are securely stored. No manual changes should ever be made to the state file.

2. **Terraform directory**:
    When you execute `terraform init`, a `.terraform` directory is created in the current working directory, and all the required plugins and provider files are downloaded in this directory.
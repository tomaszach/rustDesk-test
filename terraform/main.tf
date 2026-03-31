
terraform {
	required_providers {
		google= {
			source = "hashicorp/google"
			version = "~> 5.0"
		}
	}
}


provider "google" {
	project = "rustDesk"
	region = "europe-central2"
}

resource "google_compute_instance" "rustDesk" {
	name		= "rustDesk-vm"
	machine_type	= "e2-micro"
	zone		= "europe-central2-A"
	
	boot_disk{
		initialize_params {
			image= "debian-cloud/debian-13"
		}
	}
	
	network_interface {
	network = "default"
	access_config {}
	}
	tags = ["rustDesk"]
	
//	metadata = {
//    ssh-keys = "nanisnumber11:${file("~/.ssh/id_ed25519.pub")}"
//  }
}

resource "google_compute_firewall" "rustdesk" {
  name    = "allow-rustdesk"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["21115", "21116", "21117", "21118", "21119"]
  }

  allow {
    protocol = "udp"
    ports    = ["21116"]
  }

  target_tags   = ["rustDesk"]
  source_ranges = ["0.0.0.0/0"] 
}

output "vm_external_ip" {
  value = google_compute_instance.rustDesk.network_interface[0].access_config[0].nat_ip
}

output "vm_internal_ip" {
  value = google_compute_instance.rustDesk.network_interface[0].network_ip
}

output "ssh_command" {
  value = "ssh nanisnumber11@${google_compute_instance.rustDesk.network_interface[0].access_config[0].nat_ip}"
}

output "vm_tags" {
  value = google_compute_instance.rustDesk.tags
}

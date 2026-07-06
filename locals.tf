locals {
  names = {
    # storage_account = "stswmlabfirmware01"
    # postgres_server = "psql-swm-lab-eastus2-private"
    key_vault = "kv-swm-lab"
  }

  context = {
    "project" : "Az-Learning-Project-Akamai-AGW-VMs",
    "environment" : "dev",
    "owner" : "Alzaidy"
  }
}
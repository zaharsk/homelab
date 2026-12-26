ui = "true"
log_level = "INFO"
disable_mlock = "true"

storage "raft" {
  path    = "/vault/file"
  node_id = "raft_master"
}

listener "tcp" {
  address = "0.0.0.0:8200"
  cluster_address = "0.0.0.0:8201"
  tls_disable = "true"
}

seal "ocikms" {
  "crypto_endpoint" = "https://envs7hxcaadwm-crypto.kms.eu-frankfurt-1.oraclecloud.com"
  "key_id" = "ocid1.key.oc1.eu-frankfurt-1.envs7hxcaadwm.abtheljtphj42vjuosn2musgkm5ajmtttckzjymrbkcw24tcn7xnfyfx66tq"
  "management_endpoint" = "https://envs7hxcaadwm-management.kms.eu-frankfurt-1.oraclecloud.com"
}


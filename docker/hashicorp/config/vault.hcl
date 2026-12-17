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
  key_id               = "ocid1.key.oc1.eu-frankfurt-1.envr7cmmaabjk.abtheljrtfhqfieism4sh2gab4cdooxzztacs33wbsojojie6ye4nkco4twa"
  crypto_endpoint      = "https://envr7cmmaabjk-crypto.kms.eu-frankfurt-1.oraclecloud.com"
  management_endpoint  = "https://envr7cmmaabjk-management.kms.eu-frankfurt-1.oraclecloud.com"
}
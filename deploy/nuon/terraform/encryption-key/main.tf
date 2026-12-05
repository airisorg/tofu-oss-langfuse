# Langfuse's ENCRYPTION_KEY: exactly 64 hexadecimal characters (256 bits). Nuon's setup stack can only generate
# 63 letters and digits, so this key is made here instead and written to the Kubernetes Secret the chart reads, the
# same way Nuon writes the other secrets (its own Secret in the langfuse namespace, key "value").
#
# The key stays the same across deploys: replacing it would make what Langfuse already encrypted unreadable. Unlike
# the setup stack's secrets it is in this module's Terraform state (marked sensitive, never an output).

# random_bytes (not random_id) because the provider marks its hex sensitive, so plans and Nuon's plan view never
# show it.
resource "random_bytes" "encryption_key" {
  length = 32
}

resource "kubernetes_secret_v1" "encryption_key" {
  metadata {
    name      = "langfuse-encryption-key"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/part-of" = "langfuse"
      "install.nuon.co/id"        = var.install_id
    }
  }

  data = {
    value = random_bytes.encryption_key.hex
  }

  type = "Opaque"
}

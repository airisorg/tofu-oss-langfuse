# The langfuse namespace exists before Nuon copies the app's secrets into it (the "sync secrets" step runs right after
# the sandbox), and ClickHouse's volumes get an encrypted gp3 EBS StorageClass (EKS Auto Mode has none by default).
additional_namespaces = ["langfuse"]

ebs_storage_class = {
  enabled = true
  name    = "ebs-auto"
}

# The maintenance role ships updates to the Helm releases, so it needs to act in the cluster; the provision and
# deprovision roles already have cluster admin by the sandbox's defaults. The cluster's API stays private: the runner
# reaches it from inside the VPC.
maintenance_role_eks_access_entry_policy_associations = {
  cluster_admin = {
    policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
    access_scope = {
      type = "cluster"
    }
  }
}

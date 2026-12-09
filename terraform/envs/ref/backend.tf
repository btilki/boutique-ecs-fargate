# Remote state — configured via partial backend file (gitignored).
# Topic 03: terraform init -backend-config=../../backend.hcl
#
# TODO(topic-04): root module resources live alongside this file.

terraform {
  backend "s3" {}
}

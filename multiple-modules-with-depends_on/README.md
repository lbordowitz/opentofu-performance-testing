# Determine cause of slowdown when using depends_on

We want to determine the root cause of an exponential slowdown when using multiple modules and depends_on, which is present in OpenTofu but apparently fixed in Terraform.

## Used to validate:

### Multiple modules with many depends_on https://github.com/opentofu/opentofu/issues/2987
CPU / RAM / STORAGE

Before:
...
After:
...

Additional notes
tofu plan  16.92s user 0.60s system 343% cpu 5.097 total
terraform plan  11.97s user 0.55s system 289% cpu 4.332 total

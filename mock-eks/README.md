# Determine cause of slowdown when using depends_on

We want to determine the root cause of an exponential slowdown when using multiple modules and depends_on, which is present in OpenTofu but apparently fixed in Terraform.

Note: do not run `tofu plan` or `tofu apply`, only run `tofu test`.

## Used to validate:

### Multiple modules with many depends_on https://github.com/opentofu/opentofu/issues/2987
CPU / RAM / STORAGE

Before:
...
After:
...

Additional notes

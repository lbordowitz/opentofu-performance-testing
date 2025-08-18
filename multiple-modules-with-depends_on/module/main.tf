resource "tfcoremock_simple_resource" "mod_mock" {
    string = "module resource"
}

output "out" {
    value = tfcoremock_simple_resource.mod_mock.string
}

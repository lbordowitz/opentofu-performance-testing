locals {
    
}

module "mod1" {
    source = "./module"
    count = 1000
}

module "mod2" {
    source = "./module"
    count = 1000

    depends_on = [module.mod1]
}

module "mod3" {
    source = "./module"
    count = 100

    depends_on = [module.mod1, module.mod2]
}

module "mod4" {
    source = "./module"
    count = 100

    depends_on = [module.mod1, module.mod2, module.mod3]
}

module "mod5" {
    source = "./module"
    count = 100

    depends_on = [module.mod1, module.mod2, module.mod3, module.mod4]
}
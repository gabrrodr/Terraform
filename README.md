# Terraform day to day diary

## Day 1 
the beginning of my studies for better specialization in cloud engineering

I spent about 3 hours reading documentation and making notes, then made a simple .tf that creates a docker container with nginx running inside. 

I explored a bit with the variables and outputs file.

I then added a volume because i wanted to print a simple message and understand how i could mount an html page into the container in HCL!

Bottom line this was half a day well spent!!

<img width="681" height="395" alt="imagen" src="https://github.com/user-attachments/assets/a7079948-249b-4786-98bd-ad3df9e19327" />

## Day 2
I now created a local_file resource and experimented with .tfvars files.

Questions I can now easily answer:

1. What's the difference between a variable and a resource?

A resource is any infrastructure object you want to create and manage with Terraform.
A variable are dynamic and alterable values of resource configuration values. You can have variable blocks and then reference the block, inject them in the command line, have enviroment variables, etc. This way resources and modules are reusable and not hardcoded.

2. What is the difference between var.name and local.name?

As you can deduct from the name. a var.name is a VARIABLE name. It is not hardcoded and its injected into the configuration from a variable block, command line, .tfvars file...
A local.name is hardcoded and its defined internally in my terraform code. Its usually for repetitive or complex values that i dont want to change ever and for keeping my code clean.

3. What happens if a variable has no default?

Since a default value is mandatory it either prompts you to enter a value or gives and error message (in Automated, CI/CD Pipeline).

4. Why is variable validation useful?

When you give the user power to change code through variables you need to establish a set of rules applied through validations because the code also only works within a set of rules. You dont want it to break or for the user/developer to not understand what is filing. validations give you a sense of where the issues are when something regarding variables goes wrong because of the error messages.


I Then went into Outputs, Locals and Data sources.

I defined The outputs i wanted.
Locals helped me define an expression that i needed it to be reusable.
Here is where Terraform got really useful for me: Data sources

I tested this with a simple input.txt file that existed already in my repo so that Terraform would read it and give me the content in an output. 
What made it useful for me is that if you're going into a company that is deploying an app with, for example,  Azure, I wouldnt want to create a new virtual network. The company already has one. And now I know how to retrieve it and deploy my application into it.

While resources create/update/destroy infrastructure, data retrieves. Its read-only.

This example helped me out a lot to see this implemented in a real life scenario:

Imagine youre deploying an Azure Virtual Machine or a Kubernetes cluster, and it needs to live inside a Virtual Network.
If your team is responsible for creating the VNet from scratch within this specific Terraform project, you define a resource.

```hcl
resource "azurerm_virtual_network" "main" {
  name                = "production-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = "eastus"
  resource_group_name = "rg-networking"
}
```

If they already created the Virtual Network in a separate Terraform project or directly in the Azure Portal, you just need to reference its ID so your subnets or virtual machines can attach to it

```hcl
data "azurerm_virtual_network" "existing" {
  name                = "production-vnet"
  resource_group_name = "rg-networking"
}

resource "azurerm_subnet" "internal" {
  name                 = "internal-subnet"
  resource_group_name  = "rg-networking"
  virtual_network_name = data.azurerm_virtual_network.existing.name
  address_prefixes     = ["10.0.1.0/24"]
}
```
Then I applied what I learned to a more realistic work setting.
Assuming my company has 3 environments:
- Dev
- Staging
- Prod

And each one needs:
- A Vnet
- A subnet
- Security rules
- some Infrastructure resources

Instead of writing the same Terraform code 3 times I created a module.

The terraform_2/modules/text_files is my first reusable module

Terraform module architecture

![alt text](image-1.png)


## Day 3

What is Terraform state?
Terraform's record.

When you run terraform init and apply and Terraform creates a file or container or whatever it is your resource says to create, it creates a state file.
Later, terraform remembers what it created so it can compare it with what you are asking it to do the next time.

![alt text](image.png)

Why is it important?

Lets say Im working on a company infrastructure project.
3 VMS
2 Vnet
5 storage accounts
10 security rules

Terraform needs to know which infrastructure objects correspond to each resource. it does this recording those relationships with state

Never commit these files to github because the can contain passwords and tokens, etc even when configured as sensistive

```bash
terraform state list
```
This shows resouce addresses Terraform tracks.

I can inspect each resource with:

```bash
terraform state show data.local_file.input_file
```

I can mv (change resource address. doesnt move real infrastructure), rm (remove resource from state tracking. diff than destroying the object), pull (read current state snapshot) and push (write a state snapshot)

TERRAFORM DEPENDENCIES

How does terraform know which resource to create first?
Implicit dependencies: when resource B references resource A, terraform understands it needs A first

Explicit dependencies: depends_on = []
For when Terraform cant automatically detect dependencies.

TERRAFORM LYFECYCLE rules

Create resource -> Update resource -> Destroy resource

sometimes we want to control how terraform handles changes so we use: lifecycle block

example: 
create new resource before destroying old one (like for a production server)
prevent something to be destroyed, so terraform rejects a plan where the resource is destroyed
Ignoe changes done to, for ex, tags. because they happen to be managed by another system

```hcl
lifecycle {
  create_before_destroy = true
  prevent_destroy = true
  ignore_changes = [tags]
}
```

IMPORTING EXISTING RESOURCES

Imagine: your company already has infrastructure
Someone created a resource manually in azure
But now team wants terraform to manage it

how do you di it? Import it


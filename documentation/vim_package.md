# vim_package

Install the distribution's Vim package, with optional extra packages.

## Actions

* `:install` (default): install the editor packages and requested extras.
* `:remove`: remove those same explicitly managed packages and extras.

## Properties

* `packages` (Array): defaults to `vim-minimal` and `vim-enhanced` on RHEL and
  Fedora, and `vim` elsewhere. This preserves the previous package recipe.
* `extra_packages` (Array): additional packages, empty by default. Verify that
  they exist in the target distribution's configured repositories.

```ruby
vim_package 'editor' do
  extra_packages ['vim-doc']
end
```

Pass the same packages and extras when removing a customised installation.

A single package name also works for either list. Duplicate packages are
managed once. Use `versions` to pin individual package names on install,
and `options` to pass package manager arguments. Use `:upgrade` to request
the latest versions instead. Set `retain_extras true` to leave extras
installed on removal.

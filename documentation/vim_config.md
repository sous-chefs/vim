# vim_config

Manage an entire vimrc at an absolute path. The parent directory must exist.
Choose a file Vim already reads or supply it with `vim -u`. The default
`:create` action writes a root-owned file with mode `0644`. Override
`owner`, `group` and `mode` for user files. Use `:delete` to remove it.

On openSUSE Leap 16, install the optional runtime files for color schemes,
including `default`, before loading this configuration.

```ruby
vim_package 'editor' do
  extra_packages 'vim-data' if platform_family?('suse')
end

vim_config '/etc/vim/vimrc.local' do
  settings number: true, wrap: false, tabstop: 4
  filetype :plugin_indent
  syntax true
  colorscheme 'default'
  leader ','
  mappings 'n' => { '<leader>w' => ':write<CR>' }
  sources ['/etc/vim/shared settings.vim']
  commands ['set ruler']
end
```

Boolean options become set or unset flags. Spaces in option values are
escaped. Filetype policies are `:on`, `:off`, `:plugin`, `:indent` and
`:plugin_indent`. Mapping keys select the single-letter Vim mode and the
bindings are nonrecursive. Source files load in order before final commands.
Use trusted recipe inputs because Vim executes these settings at startup.

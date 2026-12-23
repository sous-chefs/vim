# frozen_string_literal: true

vim_package 'editor'

vim_config '/etc/chef-vimrc' do
  settings number: true, wrap: false, tabstop: 4
  syntax true
  filetype :plugin_indent
  colorscheme 'default'
  leader ','
  mappings 'n' => { '<leader>w' => ':write<CR>' }
end

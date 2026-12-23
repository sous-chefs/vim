# frozen_string_literal: true

require 'spec_helper'

describe 'managed editor settings' do
  platform 'debian', '12'
  step_into :vim_package, :vim_config

  context 'with package overrides' do
    recipe do
      vim_package 'editor' do
        packages %w(vim vim)
        versions 'vim' => '9.1'
        options ['--no-install-recommends']
        extra_packages %w(vim vim-doc vim-doc)
      end
    end
    it { is_expected.to install_package('vim').with(version: '9.1', options: ['--no-install-recommends']) }
    it { is_expected.to install_package('vim-doc') }
  end

  context 'with a lifecycle policy' do
    recipe do
      vim_package 'editor' do
        packages 'vim'
        action :upgrade
      end
      vim_package 'legacy' do
        packages 'vim-tiny'
        extra_packages 'vim-doc'
        retain_extras true
        action :remove
      end
    end
    it { is_expected.to upgrade_package('vim') }
    it { is_expected.to remove_package('vim-tiny') }
    it { is_expected.not_to remove_package('vim-doc') }
  end

  context 'with a custom vimrc' do
    recipe do
      vim_config '/tmp/editor.vim' do
        settings number: true, wrap: false, tabstop: 4, statusline: 'a b'
        filetype :plugin_indent
        syntax true
        colorscheme 'default'
        leader ','
        mappings 'n' => { '<leader>w' => ':write<CR>' }
        sources ['/etc/vim/local settings.vim']
        commands ['set ruler']
        mode '0640'
      end
      vim_config '/tmp/old.vim' do
        action :delete
      end
    end
    it { is_expected.to delete_file('/tmp/old.vim') }
    it 'writes settings and loads extra files in order' do
      is_expected.to create_file('/tmp/editor.vim').with(mode: '0640', content: <<~VIM)
        set number
        set nowrap
        set tabstop=4
        set statusline=a\\ b
        filetype plugin indent on
        syntax enable
        colorscheme default
        let mapleader = ','
        nnoremap <leader>w :write<CR>
        execute 'source ' . fnameescape('/etc/vim/local settings.vim')
        set ruler
      VIM
    end
  end
end

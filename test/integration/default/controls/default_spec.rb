# frozen_string_literal: true

describe command(%q(vim -Nu /etc/chef-vimrc -n -i NONE -es -c 'if !&number || &wrap || &tabstop != 4 || empty(maparg(",w", "n")) | cquit | endif' -c 'qa!')) do
  its('exit_status') { should eq 0 }
end

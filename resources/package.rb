# frozen_string_literal: true

provides :vim_package
unified_mode true

property :packages, [String, Array], default: lazy {
  platform_family?('rhel', 'fedora') ? %w(vim-minimal vim-enhanced) : ['vim']
}
property :extra_packages, [String, Array], default: []
property :versions, Hash, default: {}
property :options, [String, Array]
property :retain_extras, [true, false], default: false

default_action :install

%i(install upgrade remove).each do |operation|
  action operation do
    core = Array(new_resource.packages).uniq
    extras = Array(new_resource.extra_packages).uniq - core
    extras = [] if operation == :remove && new_resource.retain_extras
    pins = new_resource.versions.transform_keys(&:to_s)
    [core, extras].each do |names|
      pinned, remaining = names.partition { |name| operation == :install && pins.key?(name) }
      pinned.each do |name|
        package name do
          version pins.fetch(name)
          options new_resource.options if new_resource.options
        end
      end
      next if remaining.empty?

      package remaining do
        options new_resource.options if new_resource.options
        action operation
      end
    end
  end
end

# frozen_string_literal: true

provides :vim_config
unified_mode true

property :path, String, name_property: true, regex: %r{\A/[^\r\n]+\z}
property :owner, String, default: 'root'
property :group, String, default: 'root'
property :mode, String, default: '0644', regex: /\A0[0-7]{3}\z/
property :settings, Hash, default: {}
property :filetype, Symbol, equal_to: %i(off on plugin indent plugin_indent)
property :syntax, [true, false]
property :colorscheme, String, regex: /\A[\w.-]+\z/
property :leader, String
property :mappings, Hash, default: {}
property :sources, Array, default: []
property :commands, Array, default: []

action_class do
  def single_line(value)
    raise ArgumentError, 'Expected one Vim configuration line' if value.to_s.match?(/[\r\n]/)

    value.to_s
  end

  def literal(value)
    "'#{single_line(value).gsub("'", "''")}'"
  end

  def render_settings
    new_resource.settings.map do |key, value|
      raise ArgumentError, 'Invalid Vim option' unless key.to_s.match?(/\A[a-zA-Z]+\z/)

      case value
      when true then "set #{key}"
      when false then "set no#{key}"
      else
        escaped = single_line(value).gsub(/[\s\\|"]/) { |char| "\\#{char}" }
        "set #{key}=#{escaped}"
      end
    end
  end

  def render_config
    lines = render_settings
    if new_resource.filetype
      policy = new_resource.filetype.to_s.tr('_', ' ')
      policy << ' on' unless %w(on off).include?(policy)
      lines << "filetype #{policy}"
    end
    lines << (new_resource.syntax ? 'syntax enable' : 'syntax off') unless new_resource.syntax.nil?
    lines << "colorscheme #{new_resource.colorscheme}" if new_resource.colorscheme
    lines << "let mapleader = #{literal(new_resource.leader)}" if new_resource.leader
    new_resource.mappings.each do |mode, entries|
      raise ArgumentError, 'Unsupported mapping mode' unless %w(n v x s o i l c t).include?(mode.to_s)

      entries.each { |key, value| lines << "#{mode}noremap #{single_line(key)} #{single_line(value)}" }
    end
    new_resource.sources.each { |path| lines << "execute 'source ' . fnameescape(#{literal(path)})" }
    lines.concat(new_resource.commands.map { |line| single_line(line) })
    lines.join("\n") + "\n"
  end
end

action :create do
  rendered = render_config
  file new_resource.path do
    owner new_resource.owner
    group new_resource.group
    mode new_resource.mode
    content rendered
  end
end

action :delete do
  file new_resource.path do
    action :delete
  end
end

# Cookbook:: rbale
# Provider:: config

action :add do
  begin
    config_dir = new_resource.config_dir
    ale_nodes = new_resource.ale_nodes

    dnf_package 'redborder-ale' do
      action :upgrade
    end

    dnf_package 'zeromq-devel' do
      action :upgrade
    end

    directory config_dir do
      owner 'redborder-ale'
      group 'redborder-ale'
      mode '700'
      action :create
    end

    execute 'scan_aps_ale' do
      ignore_failure true
      command 'rvm ruby-3.4.11@global do /usr/bin/rb_scan_ale.rb; exit 0'
      action :nothing
      notifies :restart, 'service[redborder-ale]', :delayed
    end

    template '/etc/redborder-ale/config.yml' do
      source 'rb-ale_config.yml.erb'
      owner 'root'
      group 'root'
      mode '0644'
      retries 2
      cookbook 'rbale'
      variables(ale_nodes: ale_nodes)
      notifies :run, 'execute[scan_aps_ale]', :delayed
      notifies :restart, 'service[redborder-ale]', :delayed
    end

    service 'redborder-ale' do
      service_name 'redborder-ale'
      ignore_failure true
      supports status: true, reload: true, restart: true
      action [:enable, :start]
    end

    Chef::Log.info('cookbook redborder-ale has been processed.')
  rescue => e
    Chef::Log.error(e.message)
  end
end

action :remove do
  begin
    service 'redborder-ale' do
      service_name 'redborder-ale'
      supports status: true, restart: true, start: true, enable: true, disable: true
      action [:disable, :stop]
    end
    Chef::Log.info('cookbook redborder-ale has been processed.')
  rescue => e
    Chef::Log.error(e.message)
  end
end

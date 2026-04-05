require 'mysql2'

module DisableMysqlSSL
  def initialize(opts = {})
    opts[:ssl_mode] = :disabled
    super(opts)
  end
end

Mysql2::Client.prepend(DisableMysqlSSL)# Désactiver SSL pour la connexion MariaDB/XAMPP locale
module ActiveRecord
  module ConnectionAdapters
    class Mysql2Adapter
      alias_method :orig_new_client, :new_client rescue nil

      def configure_connection
        @connection.query("SET NAMES utf8mb4")
      rescue
        # ignore
      end
    end
  end
end

Mysql2::Client.default_query_options.merge!(
  ssl_mode: :disabled
)
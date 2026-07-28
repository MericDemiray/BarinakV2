using MySqlConnector;
using Microsoft.Extensions.Configuration;

namespace IlkBarinakProjem.Data;

public class MySqlDb
{
    public string ConnectionString { get; }

    public MySqlDb(IConfiguration configuration)
    {
        // appsettings.json'dan okunamazsa boş string atanarak null uyarıları engellenir
        ConnectionString = configuration.GetConnectionString("DefaultConnection") ?? "";
    }

    public MySqlConnection GetConnection()
    {
        return new MySqlConnection(ConnectionString);
    }
}
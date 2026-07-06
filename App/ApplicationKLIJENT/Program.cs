using System;
using Microsoft.Data.SqlClient;
using System.Data;

class Program
{
    private static string connectionString = "Server=localhost;Database=NekretninaDB;User Id=sa;Password=ProgramiranjeRepoPodataka123!;TrustServerCertificate=True;";

    static void Main(string[] args)
    {
        Console.WriteLine("=== KLIJENTSKA APLIKACIJA ===");

        using (SqlConnection connection = new SqlConnection(connectionString))
        {
            try
            {
                connection.Open();

                using (SqlCommand cmdRole = new SqlCommand("sys.sp_setapprole", connection))
                {
                    cmdRole.CommandType = CommandType.StoredProcedure;
                    cmdRole.Parameters.AddWithValue("@rolename", "DataProviderKLIJENT");
                    cmdRole.Parameters.AddWithValue("@password", "KlijentSifra123!");
                    cmdRole.ExecuteNonQuery();
                    Console.WriteLine("[OK] Aplikaciona uloga DataProviderKLIJENT uspešno aktivirana.");
                }

                Console.WriteLine("\n--- Pregled oglasa za klijente (Bez JMBG-a) ---");
                string query = "SELECT Adresa, Cena, Tip, [Ime vlasnika] FROM api_klijent.VwOglas;";
                using (SqlCommand cmdSelect = new SqlCommand(query, connection))
                {
                    using (SqlDataReader reader = cmdSelect.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            Console.WriteLine($"Nekretnina: {reader["Adresa"]} | Cena: {reader["Cena"]} EUR | Tip: {reader["Tip"]} | Vlasnik: {reader["Ime vlasnika"]}");
                        }
                    }
                }

                Console.WriteLine("\n[TEST] Pokušaj pozivanja zabranjene procedure unosa...");
                string forbiddenQuery = "EXEC api_agent.UnesiVlasnika 'Test', 'Test', '123', '123';";
                using (SqlCommand cmdForbidden = new SqlCommand(forbiddenQuery, connection))
                {
                    cmdForbidden.ExecuteNonQuery();
                }
            }
            catch (SqlException ex)
            {
                Console.WriteLine($"[OČEKIVANA BAZNA GREŠKA]: {ex.Message}");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"[GREŠKA] {ex.Message}");
            }
        }
    }
}
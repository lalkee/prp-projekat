using System;
using Microsoft.Data.SqlClient;
using System.Data;

class Program
{
    private static string connectionString = "Server=localhost;Database=NekretninaDB;User Id=sa;Password=ProgramiranjeRepoPodataka123!;TrustServerCertificate=True;";

    static void Main(string[] args)
    {
        Console.WriteLine("=== AGENTSKA APLIKACIJA ===");

        using (SqlConnection connection = new SqlConnection(connectionString))
        {
            try
            {
                connection.Open();

                // 1. Aktivacija aplikativne uloge
                using (SqlCommand cmdRole = new SqlCommand("sys.sp_setapprole", connection))
                {
                    cmdRole.CommandType = CommandType.StoredProcedure;
                    cmdRole.Parameters.AddWithValue("@rolename", "DataProviderAGENT");
                    cmdRole.Parameters.AddWithValue("@password", "AgentSifra123!");
                    cmdRole.ExecuteNonQuery();
                    Console.WriteLine("[OK] Aplikaciona uloga DataProviderAGENT uspešno aktivirana.");
                }

                // 2. Unos novog vlasnika (Unutar procedure se ključ sam otvara i zatvara)
                using (SqlCommand cmdInsert = new SqlCommand("api_agent.UnesiVlasnika", connection))
                {
                    cmdInsert.CommandType = CommandType.StoredProcedure;
                    cmdInsert.Parameters.AddWithValue("@ime", "Марко");
                    cmdInsert.Parameters.AddWithValue("@prezime", "Марковић");
                    cmdInsert.Parameters.AddWithValue("@jmbgClean", "0101990710011");
                    cmdInsert.Parameters.AddWithValue("@telefon", "38164111222");

                    cmdInsert.ExecuteNonQuery();
                    Console.WriteLine("[OK] Novi vlasnik uspešno unet kroz api_agent.UnesiVlasnika.");
                }

                // 3. Pregled nekretnina (Pozivom procedure koja interno dekriptuje JMBG)
                Console.WriteLine("\n--- Pregled nekretnina (Agent vidi JMBG) ---");
                
                using (SqlCommand cmdSelect = new SqlCommand("api_agent.UprNekretnineZaAgenta", connection))
                {
                    cmdSelect.CommandType = CommandType.StoredProcedure;

                    using (SqlDataReader reader = cmdSelect.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            // Napomena: Proveri tačne nazive kolona koje vraća spec.vw_NEKRETNINA
                            Console.WriteLine($"ID: {reader["NekretninaId"]} | Adresa: {reader["Adresa"]} | Vlasnik: {reader["Ime vlasnika"]} | JMBG: {reader["JMBG"]}");
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"[GREŠKA] {ex.Message}");
            }
        }
    }
}
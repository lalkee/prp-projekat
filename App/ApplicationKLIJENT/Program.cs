using System;
using Microsoft.Data.SqlClient;
using System.Data;

class Program
{
    private static string connectionString = "Server=localhost;Database=NekretninaDB;User Id=sa;Password=ProgramiranjeRepoPodataka123!;TrustServerCertificate=True;";

    static void Main(string[] args)
    {
        Console.WriteLine("=== КЛИЈЕНТ ===");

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
                }

                while (true)
                {
                    Console.WriteLine("\n--- МЕНИ ---");
                    Console.WriteLine("1. Преглед огласа");
                    Console.WriteLine("2. Преглед некретнина");
                    Console.WriteLine("0. Излаз");
                    Console.Write("Избор: ");
                    string izbor = Console.ReadLine();

                    if (izbor == "0") break;

                    switch (izbor)
                    {
                        case "1":
                            using (SqlCommand cmd = new SqlCommand("SELECT * FROM api_klijent.VwOglas", connection))
                            {
                                using (SqlDataReader reader = cmd.ExecuteReader())
                                {
                                    while (reader.Read()) Console.WriteLine($"{reader["Adresa"]} | {reader["Cena"]} | {reader["Tip"]} | {reader["Ime vlasnika"]}");
                                }
                            }
                            break;
                        case "2":
                            using (SqlCommand cmd = new SqlCommand("SELECT * FROM api_klijent.VwNekretnina", connection))
                            {
                                using (SqlDataReader reader = cmd.ExecuteReader())
                                {
                                    while (reader.Read()) Console.WriteLine($"{reader["Adresa"]} | {reader["Povrsina"]} | {reader["TipNekretnine"]} | {reader["Ime vlasnika"]}");
                                }
                            }
                            break;
                    }
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"[Грешка] {ex.Message}");
            }
        }
    }
}
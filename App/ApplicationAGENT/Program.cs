using System;
using Microsoft.Data.SqlClient;
using System.Data;

class Program
{
    private static string connectionString = "Server=localhost;Database=NekretninaDB;User Id=sa;Password=ProgramiranjeRepoPodataka123!;TrustServerCertificate=True;";

    static void Main(string[] args)
    {
        Console.WriteLine("=== АГЕНТ ===");

        using (SqlConnection connection = new SqlConnection(connectionString))
        {
            try
            {
                connection.Open();

                using (SqlCommand cmdRole = new SqlCommand("sys.sp_setapprole", connection))
                {
                    cmdRole.CommandType = CommandType.StoredProcedure;
                    cmdRole.Parameters.AddWithValue("@rolename", "DataProviderAGENT");
                    cmdRole.Parameters.AddWithValue("@password", "AgentSifra123!");
                    cmdRole.ExecuteNonQuery();
                }

                while (true)
                {
                    Console.WriteLine("\n--- МЕНИ ---");
                    Console.WriteLine("1. Преглед свих огласа");
                    Console.WriteLine("2. Преглед некретнина");
                    Console.WriteLine("3. Унос власника");
                    Console.WriteLine("4. Постављање огласа");
                    Console.WriteLine("5. Деактивација огласа");
                    Console.WriteLine("6. Активни огласи по граду");
                    Console.WriteLine("0. Излаз");
                    Console.Write("Избор: ");
                    string izbor = Console.ReadLine();

                    if (izbor == "0") break;

                    switch (izbor)
                    {
                        case "1":
                            using (SqlCommand cmd = new SqlCommand("SELECT * FROM api_agent.VwOglas", connection))
                            {
                                using (SqlDataReader reader = cmd.ExecuteReader())
                                {
                                    while (reader.Read()) Console.WriteLine($"{reader["Adresa"]} | {reader["Cena"]} | {reader["Tip"]} | {reader["Ime vlasnika"]} | {(bool)reader["Aktivan"]}");
                                }
                            }
                            break;
                        case "2":
                            using (SqlCommand cmd = new SqlCommand("api_agent.UprNekretnineZaAgenta", connection))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;
                                using (SqlDataReader reader = cmd.ExecuteReader())
                                {
                                    while (reader.Read()) Console.WriteLine($"{reader["Adresa"]} | {reader["Ime vlasnika"]} {reader["Prezime vlasnika"]} | JMBG: {reader["JMBG"]}");
                                }
                            }
                            break;
                        case "3":
                            Console.Write("Име: "); string ime = Console.ReadLine();
                            Console.Write("Презиме: "); string prezime = Console.ReadLine();
                            Console.Write("ЈМБГ: "); string jmbg = Console.ReadLine();
                            Console.Write("Телефон: "); string telefon = Console.ReadLine();
                            using (SqlCommand cmd = new SqlCommand("api_agent.UnesiVlasnika", connection))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;
                                cmd.Parameters.AddWithValue("@ime", ime);
                                cmd.Parameters.AddWithValue("@prezime", prezime);
                                cmd.Parameters.AddWithValue("@jmbgClean", jmbg);
                                cmd.Parameters.AddWithValue("@telefon", telefon);
                                cmd.ExecuteNonQuery();
                                Console.WriteLine("Власник унет.");
                            }
                            break;
                        case "4":
                            Console.Write("Цена: "); decimal cena = decimal.Parse(Console.ReadLine());
                            Console.Write("ИД некретнине: "); long idNekretnine = long.Parse(Console.ReadLine());
                            using (SqlCommand cmd = new SqlCommand("api_agent.PostaviOglas", connection))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;
                                cmd.Parameters.AddWithValue("@cena", cena);
                                cmd.Parameters.AddWithValue("@datumObjave", DateTime.Now);
                                cmd.Parameters.AddWithValue("@aktivan", true);
                                cmd.Parameters.AddWithValue("@idNekretnine", idNekretnine);
                                cmd.ExecuteNonQuery();
                                Console.WriteLine("Оглас постављен.");
                            }
                            break;
                        case "5":
                            Console.Write("ИД огласа: "); long idOglasa = long.Parse(Console.ReadLine());
                            using (SqlCommand cmd = new SqlCommand("api_agent.DeaktivirajOglas", connection))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;
                                cmd.Parameters.AddWithValue("@idOglasa", idOglasa);
                                cmd.ExecuteNonQuery();
                                Console.WriteLine("Оглас деактивиран.");
                            }
                            break;
                        case "6":
                            Console.Write("Град: "); string grad = Console.ReadLine();
                            using (SqlCommand cmd = new SqlCommand("SELECT * FROM api_agent.FntAktivniOglasiGrad(@grad)", connection))
                            {
                                cmd.Parameters.AddWithValue("@grad", grad);
                                using (SqlDataReader reader = cmd.ExecuteReader())
                                {
                                    while (reader.Read()) Console.WriteLine($"{reader["Adresa"]} | {reader["Cena"]}");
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
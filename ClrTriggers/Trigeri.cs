using System;
using System.Data;
using System.Data.SqlClient;
using Microsoft.SqlServer.Server;

public class Trigeri
{
    [SqlTrigger(Name = "trg_UpdateCena_CLR", Target = "[impl].[tblOglas]", Event = "FOR UPDATE")]
    public static void UpdateCenaTrigger()
    {
        // 1. Pristupamo kontekstu trigera
        SqlTriggerContext trigContext = SqlContext.TriggerContext;

        // 2. Proveravamo da li je kolona 'Cena' (index 1) ažurirana
        // Tabela tblOglas: Id(0), Cena(1), DatumObjave(2), Aktivan(3), IdNekretnine(4)
        if (trigContext.IsUpdatedColumn(1))
        {
            // 3. Koristimo 'context connection=true' da izvršimo SQL unutar iste transakcije
            using (SqlConnection conn = new SqlConnection("context connection=true"))
            {
                conn.Open();

                // 4. SQL komanda koja prebacuje promene u tblHistorijaCena
                // Spajamo 'inserted' (nove vrednosti) i 'deleted' (stare vrednosti)
                string sql = @"
                    INSERT INTO impl.tblHistorijaCena (IdOglasa, StaraCena, NovaCena, VremeIzmene)
                    SELECT i.Id, d.Cena, i.Cena, GETDATE()
                    FROM inserted i
                    INNER JOIN deleted d ON i.Id = d.Id
                    WHERE i.Cena <> d.Cena;";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.ExecuteNonQuery();
                }
            }
        }
    }
}
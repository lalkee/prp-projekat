using System;
using System.Data;
using System.Data.SqlClient;
using Microsoft.SqlServer.Server;

public class Trigeri
{
    [SqlTrigger(Name = "trg_UpdateCena_CLR", Target = "[impl].[tblOglas]", Event = "FOR UPDATE")]
    public static void UpdateCenaTrigger()
    {
        SqlTriggerContext trigContext = SqlContext.TriggerContext;

        if (trigContext.IsUpdatedColumn(1))
        {
            using (SqlConnection conn = new SqlConnection("context connection=true"))
            {
                conn.Open();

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
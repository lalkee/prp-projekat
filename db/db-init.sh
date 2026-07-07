until /opt/mssql-tools/bin/sqlcmd -S sqlserver -U sa -P "$MSSQL_SA_PASSWORD" -Q "SELECT 1" > /dev/null 2>&1; do
    sleep 1
done

scripts=(
    "/db/zahtev_1.sql"
    "/db/zahtev_2.sql"
    "/db/zahtev_9.sql"
    "/db/zahtev_3.sql"
    "/db/zahtev_4.sql"
    "/db/zahtev_5.sql"
    "/db/zahtev_6.sql"
    "/db/zahtev_10.sql"
    "/db/zahtev_11.sql"
    "/db/seeding.sql"
)

for script in "${scripts[@]}"; do
    echo "Running $script"
    /opt/mssql-tools/bin/sqlcmd -S sqlserver -U sa -P "$MSSQL_SA_PASSWORD" -i "$script"
    if [ $? -ne 0 ]; then
        echo "Error running $script"
        exit 1
    fi
done

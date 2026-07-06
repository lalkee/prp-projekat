until /opt/mssql-tools/bin/sqlcmd -S sqlserver -U sa -P "$MSSQL_SA_PASSWORD" -Q "SELECT 1" > /dev/null 2>&1; do
    sleep 1
done

scripts=(
    "/db/01_kreiranje_baze_i_shema.sql"
    "/db/02_impl.sql"
    "/db/03_spec.sql"
    "/db/04_api.sql"
    "/db/05_seeding.sql"
)

for script in "${scripts[@]}"; do
    echo "Running $script"
    /opt/mssql-tools/bin/sqlcmd -S sqlserver -U sa -P "$MSSQL_SA_PASSWORD" -i "$script"
    if [ $? -ne 0 ]; then
        echo "Error running $script"
        exit 1
    fi
done

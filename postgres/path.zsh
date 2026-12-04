PATH="${BREWDIR}/opt/postgresql@16/bin:${PATH}"
# Adds libpq, required by psycopg2 Python package
LD_LIBRARY_PATH="$BREWDIR/opt/postgresql@16/lib:${LD_LIBRARY_PATH}"

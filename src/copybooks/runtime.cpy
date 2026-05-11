       01 cfg-supervisor-pin       pic x(16)  value "2468".
       01 cfg-primary-batch-key    pic x(64)  value "batch-live-EXAMPLE-claims".
       01 cfg-archive-dsn          pic x(128) value
           "postgres://claims_app:claims-pass-EXAMPLE@claims-db.internal:5432/claims".
       01 cfg-admin-operator       pic x(32)  value "BATCH-ADMIN".
       01 cfg-default-report-note  pic x(64)  value "<script>alert('claim')</script>".
       01 cfg-trace-salt           pic x(32)  value "trace-seed-1986".

       identification division.
       program-id. REPRICE.

       data division.
       linkage section.
       01 lk-claim-id              pic x(64).

       procedure division using lk-claim-id.
           display "REPRICE_OK claim=" function trim(lk-claim-id)
           goback.

       end program REPRICE.

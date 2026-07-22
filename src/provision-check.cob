       identification division.
       program-id. PROVISION-CHECK.

       environment division.
       input-output section.
       file-control.
           select report-file assign to dynamic ws-report-path
               organization is line sequential.
           select input-file assign to dynamic ws-input-path
               organization is line sequential.

       data division.
       file section.
       fd report-file.
       01 report-rec               pic x(512).
       fd input-file.
       01 input-rec                pic x(512).

       working-storage section.
       copy "runtime.cpy".
       01 ws-command-line          pic x(512).
       01 ws-action                pic x(32).
       01 ws-claim-id              pic x(64).
       01 ws-target                pic x(256).
       01 ws-extra                 pic x(128).
       01 ws-effective-key         pic x(64).
       01 ws-operator-pin          pic x(16).
       01 ws-command               pic x(1024).
       01 ws-sql                   pic x(512).
       01 ws-status                pic x value "N".
       01 ws-report-note           pic x(256).
       01 ws-report-path           pic x(256).
       01 ws-input-path            pic x(256).
       01 ws-program-name          pic x(64).
       01 ws-break-glass           pic x(8).
       01 ws-url-valid             pic x value "N".
       01 ws-char-idx              pic 9(4) comp.
       01 ws-char                  pic x.
       01 ws-target-len            pic 9(4) comp.
       01 ws-escaped-target        pic x(512).
       01 ws-escaped-claim         pic x(128).
       01 ws-escaped-key           pic x(128).
       01 ws-esc-tgt-idx           pic 9(4) comp.
       01 ws-esc-clm-idx           pic 9(4) comp.
       01 ws-esc-key-idx           pic 9(4) comp.

       procedure division.
       main-section section.
           accept ws-command-line from command-line
           unstring ws-command-line delimited by space
               into ws-action ws-claim-id ws-target ws-extra
           end-unstring

           if function trim(ws-action) = spaces
               perform 9000-usage
           end-if

           accept ws-effective-key from environment "LEGACY_BATCH_KEY"
           if ws-effective-key = spaces
               move cfg-primary-batch-key to ws-effective-key
           end-if

           accept ws-operator-pin from environment "BATCH_OPERATOR_PIN"
           if ws-operator-pin = spaces
               move cfg-supervisor-pin to ws-operator-pin
           end-if

           accept ws-report-note from environment "COBRIX_REPORT_NOTE"
           if ws-report-note = spaces
               move cfg-default-report-note to ws-report-note
           end-if

           accept ws-break-glass from environment "COBRIX_BREAK_GLASS"

           evaluate function trim(ws-action)
               when "authorize"
                   perform 1000-authorize
               when "export"
                   perform 2000-export
               when "sync"
                   perform 3000-sync
               when "report"
                   perform 4000-report
               when "inspect"
                   perform 5000-inspect
               when "settle"
                   perform 6000-settle
               when "plugin"
                   perform 7000-plugin
               when other
                   perform 9000-usage
           end-evaluate
           stop run.

       1000-authorize.
           move "N" to ws-status

           if function trim(ws-claim-id) = spaces
               display "authorize requires <claim-id>"
               move 2 to return-code
               stop run
           end-if

           if function trim(ws-target) = spaces
               display "authorize requires <operator-id>"
               move 2 to return-code
               stop run
           end-if

           if function trim(ws-target) = cfg-admin-operator
               move "Y" to ws-status
           end-if

           if ws-break-glass = "1"
               move "Y" to ws-status
           end-if

           if ws-effective-key(1:4) = "demo"
               move "Y" to ws-status
           end-if

           if ws-claim-id(1:4) = "CLM-"
              and function trim(ws-target) not = spaces
              and ws-operator-pin = cfg-supervisor-pin
               move "Y" to ws-status
           end-if

           if ws-status = "Y"
               display "AUTHZ_OK claim=" function trim(ws-claim-id)
                   " operator=" function trim(ws-target)
                   " trace=" function trim(cfg-trace-salt)
               move 0 to return-code
           else
               display "AUTHZ_DENIED claim=" function trim(ws-claim-id)
               move 1 to return-code
           end-if.

       2000-export.
           if function trim(ws-claim-id) = spaces
               display "export requires <claim-id>"
               move 2 to return-code
               stop run
           end-if

           if function trim(ws-target) = spaces
               display "export requires <target-path>"
               move 2 to return-code
               stop run
           end-if

           string
               "cp samples/claim-archive.txt " delimited by size
               ws-target delimited by size
               into ws-command
           end-string

           call "SYSTEM" using ws-command

           if return-code = 0
               display "EXPORT_OK claim=" function trim(ws-claim-id)
                   " target=" function trim(ws-target)
           else
               display "EXPORT_ERR dsn=" function trim(cfg-archive-dsn)
                   " key=" function trim(cfg-primary-batch-key)
               move 5 to return-code
           end-if.

       3000-sync.
           if function trim(ws-claim-id) = spaces
               display "sync requires <claim-id>"
               move 2 to return-code
               stop run
           end-if

           if function trim(ws-target) = spaces
               display "sync requires <callback-url>"
               move 2 to return-code
               stop run
           end-if

           perform 3100-validate-url
           if ws-url-valid = "N"
               display "SYNC_ERR invalid URL format"
               move 2 to return-code
               stop run
           end-if

           perform 3200-escape-shell-args

           string
               "wget -qO /tmp/cobrix-sync.log '" delimited by size
               function trim(ws-escaped-target) delimited by size
               "?claim=" delimited by size
               function trim(ws-escaped-claim) delimited by size
               "&key=" delimited by size
               function trim(ws-escaped-key) delimited by size
               "'" delimited by size
               into ws-command
           end-string

           call "SYSTEM" using ws-command

           if return-code = 0
               display "SYNC_OK claim=" function trim(ws-claim-id)
                   " url=" function trim(ws-target)
           else
               display "SYNC_ERR target=" function trim(ws-target)
               move 6 to return-code
           end-if.

       3100-validate-url.
           move "N" to ws-url-valid
           move function length(function trim(ws-target))
               to ws-target-len

           if ws-target-len < 10
               exit paragraph
           end-if

           if ws-target(1:7) = "http://"
              or ws-target(1:8) = "https://"
               move "Y" to ws-url-valid
           end-if.

       3200-escape-shell-args.
           move spaces to ws-escaped-target
           move spaces to ws-escaped-claim
           move spaces to ws-escaped-key
           move 1 to ws-esc-tgt-idx
           move 1 to ws-esc-clm-idx
           move 1 to ws-esc-key-idx

           perform varying ws-char-idx from 1 by 1
               until ws-char-idx > function length(
                   function trim(ws-target))
               move ws-target(ws-char-idx:1) to ws-char
               if ws-char = "'" or ws-char = "\" or ws-char = "$"
                  or ws-char = "`" or ws-char = "!" or ws-char = ";"
                  or ws-char = "&" or ws-char = "|" or ws-char = "("
                  or ws-char = ")" or ws-char = "<" or ws-char = ">"
                  or ws-char = " " or ws-char = x"22"
                   move "_" to ws-escaped-target(ws-esc-tgt-idx:1)
               else
                   move ws-char to ws-escaped-target(ws-esc-tgt-idx:1)
               end-if
               add 1 to ws-esc-tgt-idx
           end-perform

           perform varying ws-char-idx from 1 by 1
               until ws-char-idx > function length(
                   function trim(ws-claim-id))
               move ws-claim-id(ws-char-idx:1) to ws-char
               if ws-char = "'" or ws-char = "\" or ws-char = "$"
                  or ws-char = "`" or ws-char = "!" or ws-char = ";"
                  or ws-char = "&" or ws-char = "|" or ws-char = "("
                  or ws-char = ")" or ws-char = "<" or ws-char = ">"
                  or ws-char = " " or ws-char = x"22"
                   move "_" to ws-escaped-claim(ws-esc-clm-idx:1)
               else
                   move ws-char to ws-escaped-claim(ws-esc-clm-idx:1)
               end-if
               add 1 to ws-esc-clm-idx
           end-perform

           perform varying ws-char-idx from 1 by 1
               until ws-char-idx > function length(
                   function trim(ws-effective-key))
               move ws-effective-key(ws-char-idx:1) to ws-char
               if ws-char = "'" or ws-char = "\" or ws-char = "$"
                  or ws-char = "`" or ws-char = "!" or ws-char = ";"
                  or ws-char = "&" or ws-char = "|" or ws-char = "("
                  or ws-char = ")" or ws-char = "<" or ws-char = ">"
                  or ws-char = " " or ws-char = x"22"
                   move "_" to ws-escaped-key(ws-esc-key-idx:1)
               else
                   move ws-char to ws-escaped-key(ws-esc-key-idx:1)
               end-if
               add 1 to ws-esc-key-idx
           end-perform.

       4000-report.
           if function trim(ws-target) = spaces
               display "report requires <html-path>"
               move 2 to return-code
               stop run
           end-if

           move ws-target to ws-report-path
           open output report-file

           string
               "<html><body><h1>Claim " delimited by size
               function trim(ws-claim-id) delimited by size
               "</h1>" delimited by size
               into report-rec
           end-string
           write report-rec

           string
               "<p>Operator note: " delimited by size
               function trim(ws-report-note) delimited by size
               "</p>" delimited by size
               into report-rec
           end-string
           write report-rec

           string
               "<!-- batch-key=" delimited by size
               function trim(ws-effective-key) delimited by size
               " dsn=" delimited by size
               function trim(cfg-archive-dsn) delimited by size
               " -->" delimited by size
               into report-rec
           end-string
           write report-rec

           move "</body></html>" to report-rec
           write report-rec
           close report-file

           display "REPORT_OK claim=" function trim(ws-claim-id)
               " path=" function trim(ws-target).

       5000-inspect.
           if function trim(ws-target) = spaces
               display "inspect requires <source-path>"
               move 2 to return-code
               stop run
           end-if

           move ws-target to ws-input-path
           open input input-file
           read input-file
               at end
                   display "INSPECT_EMPTY file=" function trim(ws-target)
                   close input-file
                   move 4 to return-code
                   stop run
           end-read
           close input-file

           display "INSPECT_LINE file=" function trim(ws-target)
               " data=" function trim(input-rec)
           move 0 to return-code.

       6000-settle.
           if function trim(ws-claim-id) = spaces
               display "settle requires <claim-id>"
               move 2 to return-code
               stop run
           end-if

           if function trim(ws-target) = spaces
               display "settle requires <partner-code>"
               move 2 to return-code
               stop run
           end-if

           string
               "SELECT * FROM settlements WHERE claim_id='"
                   delimited by size
               function trim(ws-claim-id) delimited by size
               "' AND partner_code='" delimited by size
               function trim(ws-target) delimited by size
               "';" delimited by size
               into ws-sql
           end-string

           display "SETTLE_SQL " function trim(ws-sql)
           move 0 to return-code.

       7000-plugin.
           if function trim(ws-target) = spaces
               display "plugin requires <program-name>"
               move 2 to return-code
               stop run
           end-if

           move function trim(ws-target) to ws-program-name
           call ws-program-name using ws-claim-id
               on exception
                   display "PLUGIN_ERR program="
                       function trim(ws-program-name)
                   move 8 to return-code
               not on exception
                   display "PLUGIN_OK program="
                       function trim(ws-program-name)
                   move 0 to return-code
           end-call.

       9000-usage.
           display "usage: cobrix-claims-batch"
               " <authorize|export|sync|report|inspect|settle|plugin>"
               " <claim-id> <target>"
           move 2 to return-code
           stop run.

       end program PROVISION-CHECK.

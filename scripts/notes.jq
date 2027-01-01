# Turns the JSON report into notes that GitHub shows beside the lines of the README.
def text: gsub("%"; "%25") | gsub("\r"; "%0D") | gsub("\n"; "%0A");
def value: text | gsub(":"; "%3A") | gsub(","; "%2C");
(.file | value) as $file
| (.commands[] | select(.status != "current")
    | "::error file=\($file),line=\(.line),title=redtape::"
      + ("\(.command)\n" + (if .status == "failed" then .reason else
          ([.changes[] | select(.kind != "same") | (if .kind == "readme" then "- " else "+ " end) + .text] | join("\n")) end) | text)),
  (.images[] | select(.status != "current")
    | "::error file=\($file),line=\(.line),title=redtape::" + ("\(.file) is \(if .status == "missing" then "missing" else "out of date" end)" | text))

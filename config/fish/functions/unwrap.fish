function unwrap -d "join hard-wrapped lines: stdin -> stdout, one line per paragraph"
    # -00 = paragraph mode (blank-line-separated chunks); inner newlines -> spaces
    perl -00 -lpe 's/\n/ /g'
end

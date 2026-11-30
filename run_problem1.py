"""Rebuild the company database, run problem1_Queries.sql statement by statement
and write the SQL + output (or the error) of every question to problem1_Answers.txt."""
import os
import pymysql
from dbtools import connect, run_script

HERE = os.path.dirname(os.path.abspath(__file__))


def table_text(columns, rows):
    cells = [[("NULL" if v is None else str(v)) for v in r] for r in rows]
    widths = [max([len(c)] + [len(r[i]) for r in cells]) for i, c in enumerate(columns)]
    line = "+" + "+".join("-" * (w + 2) for w in widths) + "+"
    fmt = lambda vals: "| " + " | ".join(v.ljust(w) for v, w in zip(vals, widths)) + " |"
    out = [line, fmt(columns), line] + [fmt(r) for r in cells] + [line]
    out.append(f"{len(rows)} row(s)")
    return "\n".join(out)


def statements(path):
    """Yield (text, is_sql). Comment-only blocks are yielded with is_sql=False."""
    buf = []
    with open(path, encoding="utf-8") as f:
        for line in f:
            if not line.strip():
                if buf and all(l.lstrip().startswith("--") for l in buf):
                    yield "".join(buf).rstrip(), False
                    buf = []
                continue
            buf.append(line)
            if line.rstrip().endswith(";") and not line.lstrip().startswith("--"):
                yield "".join(buf).rstrip(), True
                buf = []
    if buf:
        yield "".join(buf).rstrip(), False


def main():
    run_script(os.path.join(HERE, "problem1_DDL.sql"))
    run_script(os.path.join(HERE, "problem1_DML.sql"))
    conn = connect("company", autocommit=True)
    out = []
    with conn.cursor() as cur:
        for text, is_sql in statements(os.path.join(HERE, "problem1_Queries.sql")):
            out.append(text)
            if not is_sql:
                out.append("")
                continue
            try:
                cur.execute(text)
                if cur.description:
                    cols = [d[0] for d in cur.description]
                    out.append("\n" + table_text(cols, cur.fetchall()))
                else:
                    out.append(f"\nOK ({cur.rowcount} row(s) affected)")
            except pymysql.MySQLError as e:
                out.append(f"\nERROR: {e}")
            out.append("")
    conn.close()
    path = os.path.join(HERE, "problem1_Answers.txt")
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    print("wrote", path)


if __name__ == "__main__":
    main()

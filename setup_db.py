"""Build the databases. Usage:  python setup_db.py          (both problems)
                              python setup_db.py 1        (company only)
                              python setup_db.py 2        (library only)"""
import os
import sys
from dbtools import run_script

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    which = sys.argv[1:] or ["1", "2"]
    for n in which:
        for kind in ("DDL", "DML"):
            name = f"problem{n}_{kind}.sql"
            print("running", name)
            run_script(os.path.join(HERE, name))
    print("done")


if __name__ == "__main__":
    main()

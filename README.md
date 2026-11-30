\# Library Catalog and Lending System



Group project for CSCI2204 Databases (KBTU).

Authors: Birzhan Zhamsap, Sabina Muratbek.



A web application (Streamlit + PostgreSQL) for browsing a library catalog

and tracking which books are on loan.



\## Requirements



\- Python 3.10+

\- PostgreSQL with a database named `library`

\- Packages from `requirements.txt` (streamlit, psycopg2-binary, pandas)



\## Setup



1\. Install dependencies:



&#x20;      pip install -r requirements.txt



2\. Create the file `.streamlit/secrets.toml` (it is not stored in Git):



&#x20;      \[postgres]

&#x20;      host = "localhost"

&#x20;      port = 5432

&#x20;      dbname = "library"

&#x20;      user = "your\_user"

&#x20;      password = "your\_password"



3\. Run the application:



&#x20;      streamlit run app.py



The app opens in the browser at http://localhost:8501.



\## Database



Tables: authors, books, authors\_book, members, loans, fines, reservation.

Also includes a view (`books\_on\_loan`), an index (`idx\_loans\_book\_id`),

a function (`calc\_fine`) and a trigger (`loans\_late\_return\_fine`) that

creates a fine automatically when a book is returned late.


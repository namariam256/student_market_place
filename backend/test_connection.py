from database import get_connection

try:
    connection = get_connection()

    if connection.is_connected():
        print("SUCCESS! Connected to the Student Marketplace database.")

    connection.close()

except Exception as error:
    print("CONNECTION FAILED:", error)
import mysql.connector

def get_connection():
    connection = mysql.connector.connect(
        host="localhost",
        user="root",
        password="jeangrew",
        database="student_marketplace"
    )
    return connection

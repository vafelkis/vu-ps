
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from getpass import getpass
import time

with open(".env") as f:
    local = f.readline().strip()
    username = f.readline().strip()
    password = f.readline().strip()
    email = f.readline().strip()
    
print(username)

options = webdriver.ChromeOptions()
options.add_argument(
    f'--user-data-dir=C:\\Users\\{local}\\AppData\\Local\\ChromeSelenium'
)

driver = webdriver.Chrome(options=options)
wait = WebDriverWait(driver, 30)

QUEUE_WORDS = [
    "queue",
    "queued",
    "eilė",
    "eilėje",
    "laukiate eilėje"
]

def check_queue():
    return any(
        word in driver.find_element(By.TAG_NAME, "body").text.lower()
        for word in QUEUE_WORDS
    )

try:
    driver.get("https://is.vu.lt/vuis/")

    wait.until(
        EC.element_to_be_clickable((By.ID, "btnLogin"))
    ).click()

    time.sleep(1)
    if ("sso" in driver.current_url):
        print("sso")
        wait.until(
                EC.element_to_be_clickable((By.ID, "button-entra-students"))
            ).click()
        username_field = wait.until(
                EC.visibility_of_element_located((By.NAME, "loginfmt"))
            )
        username_field.clear()
        username_field.send_keys(email)
        wait.until(
                        EC.element_to_be_clickable((By.ID, "idSIButton9"))
                    ).click()
    
        password_field = wait.until(
            EC.visibility_of_element_located((By.ID, "passwd"))
        )
        password_field.clear()
        password_field.send_keys(password)
        wait.until(
                EC.element_to_be_clickable((By.ID, "idSIButton9"))
            ).click()
        
    wait.until(
        EC.element_to_be_clickable((By.ID, "button-vu_ldap-studentai"))
    ).click()

    username_field = wait.until(
        EC.visibility_of_element_located((By.ID, "username"))
    )
    username_field.clear()
    username_field.send_keys(username)

    password_field = wait.until(
        EC.visibility_of_element_located((By.ID, "password"))
    )
    password_field.clear()
    password_field.send_keys(password)

    wait.until(
        EC.element_to_be_clickable((By.ID, "wp-submit"))
    ).click()

    print("Login submitted.")

    while True:
        time.sleep(2)

        if check_queue():
            print("Queue detected. Waiting...")

            while check_queue():
                time.sleep(5)

            print("Queue ended. Checking login status...")

        if driver.find_elements(By.ID, "username"):
            print("Login form still present. Login may have failed.")
            break

        if "vuis" in driver.current_url.lower():
            print("Login may have succeeded. Current URL:", driver.current_url)
            break

except Exception as e:
    print("Error:", repr(e))

input("Press Enter to close...")
driver.quit()
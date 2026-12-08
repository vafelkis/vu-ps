
import pyautogui
import pytesseract
import time

pytesseract.pytesseract.tesseract_cmd = r"C:\Program Files\Tesseract-OCR\tesseract.exe"

def find_and_click(target):
    screenshot = pyautogui.screenshot()
    data = pytesseract.image_to_data(
        screenshot,
        output_type=pytesseract.Output.DICT
    )

    for i, word in enumerate(data["text"]):
        if target.lower() in word.lower():
            x = data["left"][i] + data["width"][i] // 2
            y = data["top"][i] + data["height"][i] // 2
            pyautogui.click(x, y)
            return True

    return False

time.sleep(3)

if find_and_click("Shorts"):
    print("Clicked Shorts!")
else:
    print("Text not found.")

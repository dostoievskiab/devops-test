from flask import Flask
import random

app = Flask(__name__)

@app.route('/')
def pedro_counter():
    pedros = random.randint(1, 10)
    if pedros < 9:
        return f'How many Pedros exist in the team? {random.randint(1, 10)}', 200
    else:
        return f'That is too many Pedros!', 500

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
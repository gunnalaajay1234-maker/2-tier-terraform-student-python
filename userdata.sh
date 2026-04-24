#!/bin/bash
sudo dnf update -y
sudo dnf install python3-pip -y
pip3 install flask flask-sqlalchemy pymysql gunicorn

mkdir -p /home/ec2-user/student-app
cd /home/ec2-user/student-app

# Create config.py
cat <<EOF > config.py
import os
class Config:
    SQLALCHEMY_DATABASE_URI = "mysql+pymysql://${db_user}:${db_password}@${db_host}/${db_name}"
    SQLALCHEMY_TRACK_MODIFICATIONS = False
EOF

# Create app.py
cat <<EOF > app.py
from flask import Flask, request, jsonify
from flask_sqlalchemy import SQLAlchemy
from config import Config

app = Flask(__name__)
app.config.from_object(Config)
db = SQLAlchemy(app)

class Student(db.Model):
    __tablename__ = 'students'
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    email = db.Column(db.String(120), unique=True, nullable=False)
    course = db.Column(db.String(100), default='General')

    def to_dict(self):
        return {'id': self.id, 'name': self.name, 'email': self.email, 'course': self.course}

@app.route('/')
def home():
    return jsonify({'message': 'API is running!'})

@app.route('/students', methods=['GET'])
def get_students():
    students = Student.query.all()
    return jsonify([s.to_dict() for s in students])

@app.route('/students', methods=['POST'])
def add_student():
    data = request.get_json()
    new_student = Student(name=data['name'], email=data['email'], course=data.get('course'))
    db.session.add(new_student)
    db.session.commit()
    return jsonify(new_student.to_dict()), 201

if __name__ == '__main__':
    with app.app_context():
        db.create_all()
    app.run(host='0.0.0.0', port=5000)
EOF

# Start Application
# We pass variables directly into the environment for Gunicorn
export DB_HOST="${db_host}"
export DB_USER="${db_user}"
export DB_PASSWORD="${db_password}"
export DB_NAME="${db_name}"

gunicorn -w 2 -b 0.0.0.0:5000 app:app --daemon
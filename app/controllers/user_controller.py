from flask import Blueprint, render_template, session, redirect, url_for, flash
from app import db
from app.models.user import User

user_bp = Blueprint('user', __name__)

@user_bp.route('/')
def index():
    return render_template('index.html')

@user_bp.route('/perfil')
def perfil():
    if 'user_id' not in session:
        flash('Acesso restrito. Efetue o login para continuar.', 'warning')
        return redirect(url_for('auth.login'))

    usuario = db.session.get(User, session['user_id'])
    if not usuario:
        session.clear()
        flash('Sessão expirada. Faça login novamente.', 'warning')
        return redirect(url_for('auth.login'))

    return render_template('perfil.html', usuario=usuario)

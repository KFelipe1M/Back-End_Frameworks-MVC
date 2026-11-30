from app import create_app, db
from app.models.user import User

app = create_app()


def init_db():
    """Cria as tabelas no banco de dados e insere usuários iniciais de forma idempotente."""
    with app.app_context():
        db.create_all()

        usuarios_iniciais = [
            {
                "nome": "Administrador do Sistema",
                "email": "admin@email.com",
                "senha": "admin123",
                "tipo_usuario": "admin",
            },
            {
                "nome": "Marlon Silva",
                "email": "marlon@email.com",
                "senha": "senha123",
                "tipo_usuario": "comum",
            },
        ]

        criados = False
        for dados in usuarios_iniciais:
            if not User.query.filter_by(email=dados["email"]).first():
                db.session.add(User(**dados))
                criados = True

        if criados:
            db.session.commit()


if __name__ == "__main__":
    init_db()
    app.run(debug=True)

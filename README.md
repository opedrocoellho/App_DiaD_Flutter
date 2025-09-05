# Cotemig - Dia D (Simplificado)

**Foco total no que você pediu:**
- CRUD de palestras (título, palestrante, **vagas**)
- Cadastro de estudante (nome, turma, matrícula)
- Seleção **máximo 2** palestras por estudante, **respeitando o limite de vagas**

Sem SSO, sem notificações, sem mapa — para **rodar e funcionar** direto.

## Como rodar
```bash
flutter create .
flutter pub get
flutter run
```
> **Atenção:** `sqflite` funciona em Android/iOS/Desktop. No **Chrome (Web)** não é suportado.

## Uso
1. Abra **Cadastro do Estudante** e salve (nome, turma, matrícula).
2. Em **Admin: CRUD de Palestras**, crie palestras com número de vagas.
3. Em **Selecionar Palestras**, escolha até **2**; o app bloqueia se acabar a vaga.

## Dica
Quer que eu entregue uma versão Web (sem SQLite)? Posso trocar a persistência por memória/LocalStorage.

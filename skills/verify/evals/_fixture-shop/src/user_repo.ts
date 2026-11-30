export class UserRepo {
  save(user: User) { return db.run("INSERT INTO users (id, name) VALUES (?, ?)", [user.id, user.name]); }
}

# Hercey

Java web application (Jakarta EE, Hibernate, MySQL, Maven) deployed on Tomcat.

## Setup: replace the placeholder values

This repository contains **dummy placeholders** instead of real credentials. Before running, replace them with your own values.

### `src/main/resources/app.properties`

| Key | Replace with |
|---|---|
| `mail.username` (`YOUR_MAIL_USERNAME`) | Your SMTP username (e.g. a Mailtrap inbox) |
| `mail.password` (`YOUR_MAIL_PASSWORD`) | Your SMTP password |
| `app.mail` (`your-email@example.com`) | The sender / contact email address |
| `app.public.url` (`https://your-domain.example.com/hercey`) | Your public deployment URL |

Also check `mail.host`, `mail.port` and `app.url` match your environment.

### `src/main/resources/hibernate.cfg.xml`

| Property | Replace with |
|---|---|
| `hibernate.connection.username` (`YOUR_DB_USERNAME`) | Your MySQL username |
| `hibernate.connection.password` (`YOUR_DB_PASSWORD`) | Your MySQL password |

Also confirm the JDBC URL (`jdbc:mysql://localhost:3306/hercey`) points to your database.
Note: `hibernate.hbm2ddl.auto` is set to `create`, which **drops and recreates tables on every start**. Change it to `update` once you have data you want to keep.

### Keep your real values out of Git

After replacing the placeholders, stop Git from tracking your local changes to these two files:

```
git update-index --skip-worktree src/main/resources/app.properties src/main/resources/hibernate.cfg.xml
```

Both files are also listed in `.gitignore`.

## Build

```
mvn clean package
```

Deploy the generated WAR to Tomcat.

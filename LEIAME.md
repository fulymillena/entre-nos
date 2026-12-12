# Entre nós — como colocar em produção

O app é um site estático (PWA) com banco e login no **Supabase**, hospedado na **Vercel**, com o código no **GitHub**. Tudo nos planos grátis.

São 6 etapas. Faça na ordem.

---

## 1. Baixe o backup do protótipo

No protótipo (no Claude): **Configurações → Backup → Baixar backup**.
Guarde o arquivo `entre-nos-backup-AAAA-MM-DD.json`. Ele tem todas as contas, lançamentos, regras e histórico.

---

## 2. Crie o banco no Supabase

1. Crie uma conta em **supabase.com** e um **novo projeto** (anote a senha do banco; escolha a região São Paulo se aparecer).
2. No menu do projeto, abra **SQL Editor**, crie uma nova query, cole **todo** o conteúdo de `supabase/schema.sql` e clique em **Run**.
3. Em **Authentication → Users**, crie os dois usuários (**Add user**, com e-mail e senha, marcando para confirmar o e-mail automaticamente).
4. Volte ao **SQL Editor** e rode o trecho do final do `schema.sql` (passo 5), trocando pelos e-mails reais:

   ```sql
   insert into public.membros (user_id, nome)
   select id, 'Mi'  from auth.users where email = 'email-da-mi@exemplo.com'
   union all
   select id, 'Léo' from auth.users where email = 'email-do-leo@exemplo.com';
   ```

   O nome precisa ser igual ao cadastrado no app (Mi / Léo), para o app saber quem está usando.
5. Em **Authentication**, nas configurações de cadastro, **desative novos cadastros** (sign-ups). Assim ninguém além de vocês cria conta.
6. Em **Project Settings → API**, copie:
   - **Project URL**
   - **anon public key**

---

## 3. Preencha o `config.js`

Abra `config.js` e cole os dois valores:

```js
window.ENTRE_NOS = {
  url: 'https://xxxxxxxx.supabase.co',
  anonKey: 'eyJhbGciOi...'
};
```

A *anon key* pode ficar no código: ela é pública por natureza. Quem protege os dados são as regras do banco (só os membros leem e escrevem).

> Nunca coloque aqui a *service_role key*. Essa é secreta.

---

## 4. Suba o código no GitHub

1. Crie uma conta em **github.com** e um **repositório privado** (ex.: `entre-nos`).
2. Na página do repositório: **Add file → Upload files**, arraste **todos os arquivos desta pasta** (incluindo a pasta `supabase`) e confirme com **Commit changes**.

---

## 5. Publique na Vercel

1. Entre em **vercel.com** com a conta do GitHub.
2. **Add New → Project**, escolha o repositório `entre-nos` e clique em **Deploy** (não precisa configurar nada: é um site estático).
3. Em cerca de um minuto sai um endereço como `entre-nos.vercel.app`.

Daqui pra frente, toda alteração enviada ao GitHub publica sozinha.

---

## 6. Primeiro acesso

1. Abra o endereço da Vercel e entre com seu e-mail e senha.
2. Vá em **Configurações → Restaurar backup** e escolha o arquivo do passo 1. O app recarrega com todos os dados.
3. No celular, instale como app:
   - **iPhone (Safari):** botão Compartilhar → **Adicionar à Tela de Início**.
   - **Android (Chrome):** menu ⋮ → **Instalar app** (ou Adicionar à tela inicial).

O Léo faz o mesmo login com o e-mail dele. Tudo que um salva aparece na hora para o outro.

---

## Arquivos

| Arquivo | Para que serve |
|---|---|
| `index.html` | O app inteiro |
| `config.js` | Endereço e chave pública do Supabase |
| `manifest.webmanifest`, `sw.js` | Fazem o site virar app instalável (PWA) e abrir offline |
| `icon-*.png`, `apple-touch-icon.png`, `icon.svg` | Ícone do coração com cifrão |
| `supabase/schema.sql` | Tabelas e regras de segurança do banco |

## Se algo der errado

- **"Falta configurar"**: o `config.js` ainda está com `COLE_AQUI`.
- **"Acesso ainda não liberado"**: o usuário existe, mas não está na tabela `membros` (passo 2.4).
- **"E-mail ou senha incorretos"**: confira o usuário em Authentication → Users.
- **Mudança não aparece no celular**: feche e abra o app de novo (ele busca a versão nova ao abrir).

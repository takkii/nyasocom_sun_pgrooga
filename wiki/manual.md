### Ubuntu server側

```markdown
sudo apt upgrade

Try Ubuntu Pro beta with a free personal subscription on up to 5 machines.
Learn more at https://ubuntu.com/pro
```

#### 仕様

- [x] マイページ機能を実装

- [x] 記事を投稿時にユーザIDを割り振るようにしました。

※ インポートした記事ではデフォルトの0を割り振ります。

#### ログイン非表示

|[ユーザ側](https://blog.nyasocom.net/users/sign_in)|[管理者側](https://blog.nyasocom.net/admins/sign_in)|
|:-:|:-:|

※ ログイン後、google authenticatorなどで番号を発行し認証する。

 ∟ current_user.idとログインユーザのidが一致しないときraiseを発生。

#### Dockerビルド

```markdown
# ビルド
docker-compose build --no-cache

# 起動時、エラーになっていないか
docker-compose up

# 常駐
docker-compose up -d

# 常駐解除
docker-compose down
```

※ ビルド後、rubyzipのメッセージが流れる。依存しているのはrubygems/roo。

#### Docker側

```markdown
# bashでコンテナ内に入る
docker-compose exec db bash

# postgresパスワード設定
passwd postgres

# postgresユーザ切り替え
su - postgres

# スーパーユーザでログイン
psql

# role 新規ユーザ (※ .env/passwordと相違のため手動で書き換え必要)
create role takkii WITH CREATEDB login password 'h2KUzPtLwlfOGqM9xojXn8p6P';

# HINT: Must be superuser to create this extension.
ALTER ROLE takkii SUPERUSER;

# 手動でpgroonga有効化、下記に自動コマンドがある。
CREATE EXTENSION pgroonga;

# takkiiがSUPERUSERかどうか
\du
```

#### 起動

```markdown
# データセット
docker-compose exec web rails db:default_db

# pgroonga有効化
docker-compose exec web rails db:create_pgroonga

# データ入れ直し
docker-compose exec web rails db:environment:set RAILS_ENV=development
docker-compose exec web rails db:pg_default_db

# production入れ直し
docker-compose exec web rails db:environment:set RAILS_ENV=production
docker-compose exec web rails db:migrate:reset RAILS_ENV=production
docker-compose exec web rails db:create RAILS_ENV=production
docker-compose exec web rails db:migrate RAILS_ENV=production
docker-compose exec web rails db:seed RAILS_ENV=production

※ 記事は、記事一覧よりCSVをインポートすることで反映。
 ∟ インポート先はnyasocom_sun_pgroonga/import/blogs-日付.csv
```

#### 本番環境特有①

```markdown
# create key pair
cd nyasocom_sun_pgroonga
rails creadential:edit

# config/master.key
39e026d21148ce6098919ff19e1b6e70
```

#### 本番環境特有②

```markdown
docker-compose exec web rails assets:precompile RAILS_ENV=production
```

※ productionモードでスタイルシートが反映されないときに実行する。

```markdown
DISABLE_DATABASE_ENVIRONMENT_CHECK=1
```

※ 引数として、DB操作時に使う。

```markdown
# develop and test
docker-compose exec web rails c

# production
docker-compose exec web rails c -e production
```

※ 管理者とユーザ、データを入れるときに使う。

#### 管理者側

```ruby
admin = Admin.create! do |u|
u.email = 'sound_gear_0830@yahoo.co.jp'
u.password = 'Q5k2aMkV3_zfgcyJ8qj-kb7YMM6rM$JVjaqoDptrSuIG55W4EPRj9b7iBtkrQaXd'
u.password_confirmation = 'Q5k2aMkV3_zfgcyJ8qj-kb7YMM6rM$JVjaqoDptrSuIG55W4EPRj9b7iBtkrQaXd'
end
```

#### ユーザ側

```ruby
user = User.create! do |u|
u.email = 'sudoku@live.jp'
u.password = 'KZk7qUQJTbYrGPndnJ6DgqkeI@K6wo9tnOab5GT9mQ9DK39h2Cc-_DHNTXQdQUaA'
u.password_confirmation = 'KZk7qUQJTbYrGPndnJ6DgqkeI@K6wo9tnOab5GT9mQ9DK39h2Cc-_DHNTXQdQUaA'
end
```

※ seedデータ内、整理。

#### コンテナ削除

```markdown
docker ps -a

docker rm [CONTAINER ID]

# example
docker rm eea5b2620e02
docker rm eea5b2620e02 5200866fb18d
docker rm -f eea5b2620e02
```

### dockerのコンテナでディスク容量不足

```markdown
docker system prune -a --volumes
```

※ 真っ新にするときに使う。

### docker永続化データ削除

```markdown
docker-compose down -v
```

※ 使うときもある。

### 証明書発行 ([certbot](https://github.com/certbot/certbot)使用)

```markdown
docker run --rm \
  -p 443:443 -p 80:80 --name letsencrypt \
  -v "nyasocom_sun_pgroonga_certs:/etc/letsencrypt" \
  -v "nyasocom_sun_pgroonga_certs-data:/var/lib/letsencrypt" \
  certbot/certbot certonly -n \
  -m "karuma.reason@gmail.com" \
  -d blog.nyasocom.net \
  --standalone --agree-tos;
```

### 証明書再発行

```markdown
docker run --rm \
  -p 443:443 -p 80:80 --name letsencrypt \
  -v "nyasocom_sun_pgroonga_certs:/etc/letsencrypt" \
  -v "nyasocom_sun_pgroonga_certs-data:/var/lib/letsencrypt" \
  certbot/certbot renew;
```

※ 全文検索に移行、完了。

#### license_finder

```markdown
Dependencies that need approval:
@esbuild/linux-x64, 0.24.0, MIT
@fortawesome/fontawesome-free, 6.6.0, "(CC-BY-4.0 AND OFL-1.1 AND MIT)"
@parcel/watcher, 2.4.1, MIT
@parcel/watcher-linux-x64-glibc, 2.4.1, MIT
@parcel/watcher-linux-x64-musl, 2.4.1, MIT
@rails/ujs, 7.1.500, MIT
actioncable, 7.2.2, MIT
actionmailbox, 7.2.2, MIT
actionmailer, 7.2.2, MIT
actionpack, 7.2.2, MIT
actiontext, 7.2.2, MIT
actionview, 7.2.2, MIT
activejob, 7.2.2, MIT
activemodel, 7.2.2, MIT
activerecord, 7.2.2, MIT
activestorage, 7.2.2, MIT
activesupport, 7.2.2, MIT
addressable, 2.8.7, "Apache 2.0"
audiojs, 0.1.0, MIT
audiojs-rails, 1.0.1, MIT
backport, 1.2.0, MIT
base64, 0.2.0, "Simplified BSD, ruby"
bcrypt, 3.1.20, MIT
benchmark, 0.3.0, "Simplified BSD, ruby"
bigdecimal, 3.1.8, "Simplified BSD, ruby"
bindex, 0.8.1, MIT
bootsnap, 1.18.4, MIT
bootswatch, 5.3.3, MIT
braces, 3.0.3, MIT
builder, 3.3.0, MIT
bundler, 2.5.22, MIT
carrierwave, 3.0.7, MIT
carrierwave-audio, 1.0.9, MIT
chokidar, 4.0.1, MIT
chunky_png, 1.4.0, MIT
concurrent-ruby, 1.3.4, MIT
connection_pool, 2.4.1, MIT
crass, 1.0.6, MIT
cssbundling-rails, 1.4.1, MIT
csv, 3.3.0, "Simplified BSD, ruby"
date, 3.3.4, "Simplified BSD, ruby"
detect-libc, 1.0.3, "Apache 2.0"
devise, 4.9.4, MIT
devise-bootstrap-views, 1.1.0, MIT
devise-i18n, 1.12.1, MIT
dotenv, 3.1.4, MIT
dotenv-rails, 3.1.4, MIT
drb, 2.2.1, "Simplified BSD, ruby"
erubi, 1.13.0, MIT
esbuild, 0.24.0, MIT
ffi, 1.17.0, "New BSD"
fill-range, 7.1.1, MIT
font-awesome-sass, 6.5.2, MIT
globalid, 1.2.1, MIT
i18n, 1.14.6, MIT
image_processing, 1.13.0, MIT
immutable, 4.3.7, MIT
io-console, 0.7.2, "Simplified BSD, ruby"
irb, 1.14.1, "Simplified BSD, ruby"
is-extglob, 2.1.1, MIT
is-glob, 4.0.3, MIT
is-number, 7.0.0, MIT
jbuilder, 2.13.0, MIT
jquery, 3.7.1, MIT
jquery-ujs, 1.2.3, MIT
jsbundling-rails, 1.3.1, MIT
kaminari, 1.2.2, MIT
kaminari-actionview, 1.2.2, MIT
kaminari-activerecord, 1.2.2, MIT
kaminari-core, 1.2.2, MIT
kaminari-i18n, 0.5.0, MIT
listen, 3.9.0, MIT
logger, 1.6.1, "Simplified BSD, ruby"
loofah, 2.23.1, MIT
mail, 2.8.1, MIT
marcel, 1.0.4, "Apache 2.0, MIT"
micromatch, 4.0.8, MIT
mini_magick, 4.13.2, MIT
mini_mime, 1.1.5, MIT
minitest, 5.25.1, MIT
msgpack, 1.7.3, "Apache 2.0"
net-imap, 0.5.0, "Simplified BSD, ruby"
net-pop, 0.1.2, "Simplified BSD, ruby"
net-protocol, 0.2.2, "Simplified BSD, ruby"
net-smtp, 0.5.0, "Simplified BSD, ruby"
nio4r, 2.7.4, "MIT, Simplified BSD"
node-addon-api, 7.1.1, MIT
nokogiri, 1.16.7, MIT
observer, 0.1.2, "Simplified BSD, ruby"
orm_adapter, 0.5.0, MIT
ostruct, 0.6.0, "Simplified BSD, ruby"
paranoia, 3.0.0, MIT
pg, 1.5.9, "Simplified BSD"
picomatch, 2.3.1, MIT
pkg-config, 1.5.7, LGPLv2+
propshaft, 1.1.0, MIT
psych, 5.1.2, MIT
public_suffix, 6.0.1, MIT
puma, 6.4.3, "New BSD"
pygments-rouge-css, 0.1.0, MIT
racc, 1.8.1, "Simplified BSD, ruby"
rack, 3.1.8, MIT
rack-session, 2.0.0, MIT
rack-test, 2.1.0, MIT
rackup, 2.1.0, MIT
rails, 7.2.2, MIT
rails-dom-testing, 2.2.0, MIT
rails-html-sanitizer, 1.6.0, MIT
railties, 7.2.2, MIT
rake, 13.2.1, MIT
rb-fsevent, 0.11.2, MIT
rb-inotify, 0.11.1, MIT
rdoc, 6.7.0, ruby
readapt, 2.0.0, MIT
readdirp, 4.0.2, MIT
redcarpet, 3.6.0, MIT
reline, 0.5.10, ruby
responders, 3.1.1, MIT
rmagick, 6.0.1, MIT
roo, 2.10.1, MIT
rotp, 6.3.0, MIT
rouge, 4.4.0, "MIT, Simplified BSD"
rqrcode, 2.2.0, MIT
rqrcode_core, 1.2.0, MIT
ruby-sox, 0.0.3, MIT
ruby-vips, 2.2.2, MIT
rubyzip, 2.3.2, "Simplified BSD"
sass, 1.80.5, MIT
sassc, 2.4.0, MIT
securerandom, 0.3.1, "Simplified BSD, ruby"
source-map-js, 1.2.1, "New BSD"
soxi-wrapper, 0.0.2, MIT
ssrf_filter, 1.1.2, MIT
stimulus-rails, 1.3.4, MIT
stringio, 3.1.1, "Simplified BSD, ruby"
thor, 1.3.2, MIT
timeout, 0.4.1, "Simplified BSD, ruby"
to-regex-range, 5.0.1, MIT
turbo-rails, 2.0.11, MIT
tzinfo, 2.0.6, MIT
useragent, 0.16.10, MIT
warden, 1.2.9, MIT
web-console, 4.2.1, MIT
webrick, 1.8.2, "Simplified BSD, ruby"
websocket-driver, 0.7.6, "Apache 2.0"
websocket-extensions, 0.1.5, "Apache 2.0"
zeitwerk, 2.7.1, MIT
```

#### yarn licenses list

```markdown
yarn licenses v1.22.22
├─ (CC-BY-4.0 AND OFL-1.1 AND MIT)
│  └─ @fortawesome/fontawesome-free@6.6.0
│     ├─ URL: https://github.com/FortAwesome/Font-Awesome
│     ├─ VendorName: The Font Awesome Team
│     └─ VendorUrl: https://fontawesome.com/
├─ Apache-2.0
│  └─ detect-libc@1.0.3
│     ├─ URL: git://github.com/lovell/detect-libc
│     └─ VendorName: Lovell Fuller
├─ BSD-3-Clause
│  └─ source-map-js@1.2.1
│     ├─ URL: https://github.com/7rulnik/source-map-js.git
│     ├─ VendorName: Valentin 7rulnik Semirulnik
│     └─ VendorUrl: https://github.com/7rulnik/source-map-js
└─ MIT
   ├─ @esbuild/linux-x64@0.24.0
   │  └─ URL: git+https://github.com/evanw/esbuild.git
   ├─ @parcel/watcher-linux-x64-glibc@2.4.1
   │  └─ URL: https://github.com/parcel-bundler/watcher.git
   ├─ @parcel/watcher-linux-x64-musl@2.4.1
   │  └─ URL: https://github.com/parcel-bundler/watcher.git
   ├─ @parcel/watcher@2.4.1
   │  └─ URL: https://github.com/parcel-bundler/watcher.git
   ├─ @rails/ujs@7.1.500
   │  ├─ URL: https://github.com/rails/rails.git
   │  └─ VendorUrl: https://rubyonrails.org/
   ├─ audiojs@0.1.0
   ├─ bootswatch@5.3.3
   │  ├─ URL: git+https://github.com/thomaspark/bootswatch.git
   │  ├─ VendorName: Thomas Park
   │  └─ VendorUrl: https://bootswatch.com/
   ├─ braces@3.0.3
   │  ├─ URL: https://github.com/micromatch/braces.git
   │  ├─ VendorName: Jon Schlinkert
   │  └─ VendorUrl: https://github.com/micromatch/braces
   ├─ chokidar@4.0.1
   │  ├─ URL: git+https://github.com/paulmillr/chokidar.git
   │  ├─ VendorName: Paul Miller
   │  └─ VendorUrl: https://github.com/paulmillr/chokidar
   ├─ esbuild@0.24.0
   │  └─ URL: git+https://github.com/evanw/esbuild.git
   ├─ fill-range@7.1.1
   │  ├─ URL: https://github.com/jonschlinkert/fill-range.git
   │  ├─ VendorName: Jon Schlinkert
   │  └─ VendorUrl: https://github.com/jonschlinkert/fill-range
   ├─ immutable@4.3.7
   │  ├─ URL: git://github.com/immutable-js/immutable-js.git
   │  ├─ VendorName: Lee Byron
   │  └─ VendorUrl: https://immutable-js.com/
   ├─ is-extglob@2.1.1
   │  ├─ URL: https://github.com/jonschlinkert/is-extglob.git
   │  ├─ VendorName: Jon Schlinkert
   │  └─ VendorUrl: https://github.com/jonschlinkert/is-extglob
   ├─ is-glob@4.0.3
   │  ├─ URL: https://github.com/micromatch/is-glob.git
   │  ├─ VendorName: Jon Schlinkert
   │  └─ VendorUrl: https://github.com/micromatch/is-glob
   ├─ is-number@7.0.0
   │  ├─ URL: https://github.com/jonschlinkert/is-number.git
   │  ├─ VendorName: Jon Schlinkert
   │  └─ VendorUrl: https://github.com/jonschlinkert/is-number
   ├─ jquery-ujs@1.2.3
   │  ├─ URL: https://github.com/rails/jquery-ujs.git
   │  └─ VendorUrl: https://github.com/rails/jquery-ujs#readme
   ├─ jquery@3.7.1
   │  ├─ URL: https://github.com/jquery/jquery.git
   │  ├─ VendorName: OpenJS Foundation and other contributors
   │  └─ VendorUrl: https://jquery.com/
   ├─ micromatch@4.0.8
   │  ├─ URL: https://github.com/micromatch/micromatch.git
   │  ├─ VendorName: Jon Schlinkert
   │  └─ VendorUrl: https://github.com/micromatch/micromatch
   ├─ node-addon-api@7.1.1
   │  ├─ URL: git://github.com/nodejs/node-addon-api.git
   │  └─ VendorUrl: https://github.com/nodejs/node-addon-api
   ├─ picomatch@2.3.1
   │  ├─ URL: https://github.com/micromatch/picomatch.git
   │  ├─ VendorName: Jon Schlinkert
   │  └─ VendorUrl: https://github.com/micromatch/picomatch
   ├─ pygments-rouge-css@0.1.0
   │  ├─ URL: git+https://github.com/zslucky/pygments-css.git
   │  ├─ VendorName: lucky zhou
   │  └─ VendorUrl: https://github.com/richleland/pygments-css#readme
   ├─ readdirp@4.0.2
   │  ├─ URL: git://github.com/paulmillr/readdirp.git
   │  ├─ VendorName: Thorsten Lorenz
   │  └─ VendorUrl: https://github.com/paulmillr/readdirp
   ├─ sass@1.80.5
   │  ├─ URL: https://github.com/sass/dart-sass
   │  ├─ VendorName: Natalie Weizenbaum
   │  └─ VendorUrl: https://github.com/sass/dart-sass
   └─ to-regex-range@5.0.1
      ├─ URL: https://github.com/micromatch/to-regex-range.git
      ├─ VendorName: Jon Schlinkert
      └─ VendorUrl: https://github.com/micromatch/to-regex-range
Done in 0.17s.
```

更新: 2024/11/01

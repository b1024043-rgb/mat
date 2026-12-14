# supabase（DB・認証・Edge Functions）

ルートの AGENTS.md に加えて、supabase/ で作業するときの決まり。
コマンドはリポジトリのルートで実行する。

## コマンド

- ローカル起動：npx supabase start
- マイグレーション作成：npx supabase migration new 名前
- ローカルDBの作り直し：npx supabase db reset
- 型の生成：npx supabase gen types typescript --local > mobile/src/types/database.ts

## 決まり

- スキーマの変更は必ずマイグレーションで行う。ダッシュボードで直接変えない
- 適用済みのマイグレーションは書き換えない。直すときは新しいマイグレーションを作る
- 新しいテーブルは必ず RLS を有効にし、ポリシーも同じマイグレーションに書く
- スキーマを変えたら型を生成し直し、mobile/ 側の変更と同じPRに入れる
- Edge Functions は Deno ＋ TypeScript。service_role キーを使ってよいのはここだけ
- seed.sql には架空のデータだけを入れる
- 本番プロジェクトに対するコマンド（db push など）はAIが実行しない。人間が行う

## よくある失敗

（追記していく）

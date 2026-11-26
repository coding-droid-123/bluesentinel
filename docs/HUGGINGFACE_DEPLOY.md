# Deploying Blue Sentinel on Hugging Face Spaces + Vercel/Cloudflare (Free Tier)

This repository includes a root [Dockerfile](../Dockerfile), [start_hf.sh](../start_hf.sh), and [.dockerignore](../.dockerignore) configured to run both `backend` (port `7860`) and `ocean_depth_service` (internal port `8001`) in a single free-tier Hugging Face Docker Space.

---

## 1. Deploy Backend + Depth Service to Hugging Face Spaces

1. Create a new Space on [Hugging Face Spaces](https://huggingface.co/new-space):
   - **SDK**: `Docker`
   - **Hardware**: `CPU basic (16 GB RAM, 2 vCPU) — Free`
2. In your Space's `README.md`, ensure the YAML frontmatter at the top includes:
   ```yaml
   ---
   title: Blue Sentinel API
   sdk: docker
   app_port: 7860
   ---
   ```
3. Push this repository to your Space (use **Git LFS** for `backend/weights/*.onnx` and `*.pth` since model weights exceed Git's standard file size limit):
   ```bash
   git lfs install
   git lfs track "backend/weights/*.onnx" "backend/weights/*.pth"
   git remote add hf https://huggingface.co/spaces/<your-username>/<your-space-name>
   git push hf main
   ```
4. *(Recommended for persistent history)* Create a free PostgreSQL database on [Neon](https://neon.tech) or [Supabase](https://supabase.com), then in your Space **Settings → Variables and secrets**, add:
   - `DATABASE_URL` = `postgresql+asyncpg://<user>:<password>@<host>/<db>?ssl=require`

Once built, your backend URL will be:
- REST API: `https://<your-username>-<your-space-name>.hf.space`
- WebSocket: `wss://<your-username>-<your-space-name>.hf.space`

---

## 2. Deploy Frontend to Vercel or Cloudflare Pages (Free)

1. Connect this repository to **Vercel** or **Cloudflare Pages**.
2. Configure the build settings:
   - **Root Directory**: `frontend`
   - **Build Command**: `npm run build`
   - **Output Directory**: `dist`
3. Add environment variables:
   - `VITE_API_URL` = `https://<your-username>-<your-space-name>.hf.space`
   - `VITE_WS_URL` = `wss://<your-username>-<your-space-name>.hf.space`
4. Deploy.


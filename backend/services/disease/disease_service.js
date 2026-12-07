import axios from "axios";
import FormData from "form-data";
import { CookieJar } from "tough-cookie";
import { wrapper } from "axios-cookiejar-support";

//TODO make some tweaks bich ai server ywalli yekbel users ( middleware )
const YOLO_SERVER_URL = process.env.YOLO_SERVER_URL;

//Create an Axios instance with a shared CookieJar
const jar = new CookieJar();
const client = wrapper(
  axios.create({
    baseURL: YOLO_SERVER_URL,
    jar, // stores and sends cookies automatically
    withCredentials: true, // tells axios to include cookies
  })
);

export async function callSelectPlant(userId, plantType) {
  const resp = await client.post(`/select-plant`, {
    user_id: userId,
    plant_type: plantType,
  });
  return resp.data;
}

export async function callUploadImages(files) {
  const form = new FormData();
  for (const f of files) {
    form.append("images", f.buffer, f.originalname);
  }
  await client.post(`/upload-images`, form, {
    headers: form.getHeaders(),
    timeout: 60000,
  });
}

export async function callDetect() {
  const resp = await client.post(`/detect`);
  return resp.data; // { disease, confidence, boxes… }
}

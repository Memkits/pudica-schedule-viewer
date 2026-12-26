import axios from "axios"

export const uploadSchedule = async (content) => {
  await axios.post(
    "https://data-backs.chenyong.life/data/pudica-schedule-viewer",
    content,
  )
}

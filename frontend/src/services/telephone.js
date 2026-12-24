/** « +261341234567 » → « 034 12 345 67 », comme on le dicte à Madagascar. */
export function formaterTelephone(numero) {
  const m = /^\+261(\d{2})(\d{2})(\d{3})(\d{2})$/.exec(numero || '')
  return m ? `0${m[1]} ${m[2]} ${m[3]} ${m[4]}` : numero || ''
}

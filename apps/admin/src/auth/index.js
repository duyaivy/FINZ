import { apiBaseUrl } from '../config.js'
import { createAuthController } from './controller.js'

export const auth = createAuthController({ baseUrl: apiBaseUrl })

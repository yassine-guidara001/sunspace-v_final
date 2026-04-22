const Joi = require('joi');
const { SUPPORTED_ROLES, normalizeRole } = require('../utils/roles');

/**
 * Schéma de validation pour le login
 */
const loginSchema = Joi.object({
  identifier: Joi.string().min(3).max(255).required().messages({
    'string.empty': 'Email ou username est requis',
    'string.min': 'Email ou username doit avoir au moins 3 caractères',
  }),
  password: Joi.string().min(6).max(255).required().messages({
    'string.empty': 'Mot de passe est requis',
    'string.min': 'Mot de passe doit avoir au moins 6 caractères',
  }),
});

/**
 * Schéma de validation pour l'inscription
 */
const registerSchema = Joi.object({
  username: Joi.string()
    .trim()
    .min(3)
    .max(255)
    .pattern(/^[\p{L}\p{N} ._'-]+$/u)
    .required()
    .messages({
      'string.empty': 'Username est requis',
      'string.min': 'Username doit avoir au moins 3 caractères',
      'string.pattern.base':
        'Username contient des caractères non autorisés',
    }),
  email: Joi.string().email().max(255).required().messages({
    'string.empty': 'Email est requis',
    'string.email': 'Email invalide',
  }),
  password: Joi.string().min(6).max(255).required().messages({
    'string.empty': 'Mot de passe est requis',
    'string.min': 'Mot de passe doit avoir au moins 6 caractères',
  }),
  confirmPassword: Joi.string()
    .valid(Joi.ref('password'))
    .required()
    .messages({
      'any.only': 'Les mots de passe ne correspondent pas',
    }),
  role: Joi.string()
    .trim()
    .custom((value, helpers) => {
      return normalizeRole(value) ? value : helpers.error('any.invalid');
    })
    .required()
    .messages({
      'any.invalid': `Rôle invalide. Valeurs acceptées: ${SUPPORTED_ROLES.join(', ')}`,
      'string.empty': 'Rôle requis',
    }),
}).unknown(false);

const forgotPasswordSchema = Joi.object({
  email: Joi.string().email().max(255).required().messages({
    'string.empty': 'Email est requis',
    'string.email': 'Email invalide',
  }),
}).unknown(false);

const resetPasswordSchema = Joi.object({
  token: Joi.string().min(20).max(255).required().messages({
    'string.empty': 'Token de réinitialisation requis',
    'string.min': 'Token de réinitialisation invalide',
  }),
  password: Joi.string().min(6).max(255).required().messages({
    'string.empty': 'Nouveau mot de passe requis',
    'string.min': 'Le mot de passe doit avoir au moins 6 caractères',
  }),
  confirmPassword: Joi.string()
    .valid(Joi.ref('password'))
    .required()
    .messages({
      'any.only': 'Les mots de passe ne correspondent pas',
    }),
}).unknown(false);

/**
 * Schéma de validation pour le changement de mot de passe
 */
const changePasswordSchema = Joi.object({
  currentPassword: Joi.string().min(6).max(255).required().messages({
    'string.empty': 'Mot de passe actuel est requis',
    'string.min': 'Mot de passe actuel doit avoir au moins 6 caractères',
  }),
  newPassword: Joi.string().min(6).max(255).required().messages({
    'string.empty': 'Nouveau mot de passe est requis',
    'string.min': 'Nouveau mot de passe doit avoir au moins 6 caractères',
  }),
  confirmPassword: Joi.string()
    .valid(Joi.ref('newPassword'))
    .required()
    .messages({
      'any.only': 'Les mots de passe ne correspondent pas',
    }),
}).unknown(false);

module.exports = {
  loginSchema,
  registerSchema,
  changePasswordSchema,
  forgotPasswordSchema,
  resetPasswordSchema,
};

// AI-assisted change: Authenticate matching menu routes without intercepting unrelated API requests.
import { Router } from 'express';
import { requireAuth } from '../../middleware/auth.js';
import { requireInt, requireObject } from '../../validation.js';

import {
  listMenus,
  getMenu,
  createMenu,
  updateMenu,
  deleteMenu,
  addMealToMenu,
  removeMealFromMenu,
  updateMeal,
  deleteMeal,
  createMeal,
} from './service.js';

export function menusRouter() {
  const router = Router();

  router.get('/restaurants/:restaurantId/menus', requireAuth, async (request, response) => {
    const restaurantId = requireInt(
      Number(request.params.restaurantId),
      'restaurantId',
      { min: 1 }
    );

    response.json(await listMenus(request.db, restaurantId));
  });

  router.get('/restaurants/:restaurantId/menus/:menuId', requireAuth, async (request, response) => {
    const restaurantId = requireInt(Number(request.params.restaurantId), 'restaurantId', { min: 1 });
    const menuId = requireInt(Number(request.params.menuId), 'menuId', { min: 1 });

    response.json(await getMenu(request.db, restaurantId, menuId));
  });

  router.post('/restaurants/:restaurantId/menus', requireAuth, async (request, response) => {
    const restaurantId = requireInt(Number(request.params.restaurantId), 'restaurantId', { min: 1 });

    response.status(201).json(
      await createMenu(request.db, restaurantId, requireObject(request.body))
    );
  });

  router.put('/restaurants/:restaurantId/menus/:menuId', requireAuth, async (request, response) => {
    const restaurantId = requireInt(Number(request.params.restaurantId), 'restaurantId', { min: 1 });
    const menuId = requireInt(Number(request.params.menuId), 'menuId', { min: 1 });

    response.json(
      await updateMenu(request.db, restaurantId, menuId, requireObject(request.body))
    );
  });

  router.delete('/restaurants/:restaurantId/menus/:menuId', requireAuth, async (request, response) => {
    const restaurantId = requireInt(Number(request.params.restaurantId), 'restaurantId', { min: 1 });
    const menuId = requireInt(Number(request.params.menuId), 'menuId', { min: 1 });

    await deleteMenu(request.db, restaurantId, menuId);
    response.status(204).end();
  });

  router.post('/restaurants/:restaurantId/menus/:menuId/meals', requireAuth, async (request, response) => {
    const restaurantId = requireInt(Number(request.params.restaurantId), 'restaurantId', { min: 1 });
    const menuId = requireInt(Number(request.params.menuId), 'menuId', { min: 1 });
    const body = requireObject(request.body);
    const mealId = requireInt(body.mealId, 'mealId', { min: 1 });

    response.status(201).json(
      await addMealToMenu(request.db, restaurantId, menuId, mealId)
    );
  });

  router.delete('/restaurants/:restaurantId/menus/:menuId/meals/:mealId', requireAuth, async (request, response) => {
    const restaurantId = requireInt(Number(request.params.restaurantId), 'restaurantId', { min: 1 });
    const menuId = requireInt(Number(request.params.menuId), 'menuId', { min: 1 });
    const mealId = requireInt(Number(request.params.mealId), 'mealId', { min: 1 });

    await removeMealFromMenu(request.db, restaurantId, menuId, mealId);
    response.status(204).end();
  });

  router.put('/meals/:mealId', requireAuth, async (request, response) => {
    const mealId = requireInt(
      Number(request.params.mealId),
      'mealId',
      { min: 1 }
    );

    response.json(
      await updateMeal(request.db, mealId, requireObject(request.body))
    );
  });

  router.delete('/meals/:mealId', requireAuth, async (request, response) => {
    const mealId = requireInt(
      Number(request.params.mealId),
      'mealId',
      { min: 1 }
    );

    await deleteMeal(request.db, mealId);
    response.status(204).end();
  });

  router.post('/restaurants/:restaurantId/meals', requireAuth, async (request, response) => {
    const restaurantId = requireInt(
      Number(request.params.restaurantId),
      'restaurantId',
      { min: 1 }
    );

    response.status(201).json(
      await createMeal(
        request.db,
        restaurantId,
        requireObject(request.body)
      )
    );
  });

  return router;
}

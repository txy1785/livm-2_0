import request from '@/utils/request'

export interface HabitWeekDay {
  date: string
  label: string
  day: number
}

export interface HabitCard {
  id: number
  title: string
  description: string
  habitType?: number
  targetValue?: number
  unit?: string
  totalCount?: number
  totalMinutes?: number
  checkedDates: string[]
}

export interface HabitOverview {
  weekDays: HabitWeekDay[]
  habits: HabitCard[]
}

export interface HabitCreateDTO {
  templateId?: number
  name: string
  habitType: number
  isEnabled?: number
  targetValue?: number
  unit?: string
}

export interface HabitUpdateDTO {
  id?: number
  templateId?: number
  name?: string
  habitType?: number
  isEnabled?: number
  targetValue?: number
  unit?: string
}

export interface HabitCheckinCreateDTO {
  habitId: number
  checkinDate: string
  duration?: number
  note?: {
    noteType: number
    content?: string
    imageUrl?: string
  }
}

export interface HabitCheckinQuery {
  habitId: number
  startDate?: string
  endDate?: string
}

export interface HabitCheckinDate {
  id: number
  date: string
}

export const getHabitOverview = (): Promise<HabitOverview> => {
  return request.get('/api/front/habits/overview')
}

export interface HabitStats {
  labels: string[]
  dates: string[]
  focusMinutes: number[]
  checkinCounts: number[]
}

export const getHabitStats = (): Promise<HabitStats> => {
  return request.get('/api/front/habits/stats')
}

export const createHabit = (data: HabitCreateDTO): Promise<number> => {
  return request.post('/api/front/habits', data)
}

export const updateHabit = (id: number, data: HabitUpdateDTO): Promise<boolean> => {
  return request.put(`/api/front/habits/${id}`, data)
}

export const deleteHabit = (id: number): Promise<boolean> => {
  return request.delete(`/api/front/habits/${id}`)
}

export const createHabitCheckin = (data: HabitCheckinCreateDTO): Promise<number> => {
  const payload = {
    habitId: data.habitId,
    checkinDate: data.checkinDate,
    duration: data.duration,
    notes: data.note ? [data.note] : undefined,
  }
  return request.post('/api/front/habit-checkins', payload)
}

export const deleteHabitCheckin = (id: number): Promise<boolean> => {
  return request.delete(`/api/front/habit-checkins/${id}`)
}

export const listHabitCheckinDates = (query: HabitCheckinQuery): Promise<HabitCheckinDate[]> => {
  return request.get('/api/front/habit-checkins/dates', {
    params: query,
  })
}

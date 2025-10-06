import React from 'react';
import { useQuery } from 'react-query';
import {
  ChartBarIcon,
  UsersIcon,
  DocumentTextIcon,
  CpuChipIcon,
} from '@heroicons/react/24/outline';
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, BarChart, Bar } from 'recharts';

// Mock data - replace with real API calls
const mockStats = {
  totalRegions: 50,
  totalCommunities: 150,
  totalPosts: 1250,
  aiAnalyses: 890,
};

const mockChartData = [
  { name: 'Jan', posts: 400, analyses: 350 },
  { name: 'Feb', posts: 300, analyses: 280 },
  { name: 'Mar', posts: 500, analyses: 450 },
  { name: 'Apr', posts: 450, analyses: 400 },
  { name: 'May', posts: 600, analyses: 550 },
  { name: 'Jun', posts: 550, analyses: 500 },
];

const mockRecentPosts = [
  { id: 1, title: 'Новости Малмыжского района', region: 'Малмыжский район', status: 'published', timestamp: '2024-01-15 10:30' },
  { id: 2, title: 'События в Кирове', region: 'Киров', status: 'analyzing', timestamp: '2024-01-15 09:15' },
  { id: 3, title: 'Объявления Слободского', region: 'Слободской', status: 'pending', timestamp: '2024-01-15 08:45' },
];

export default function Dashboard() {
  const { data: stats, isLoading: statsLoading } = useQuery('dashboard-stats', () => 
    Promise.resolve(mockStats)
  );

  const { data: chartData, isLoading: chartLoading } = useQuery('dashboard-chart', () => 
    Promise.resolve(mockChartData)
  );

  const { data: recentPosts, isLoading: postsLoading } = useQuery('recent-posts', () => 
    Promise.resolve(mockRecentPosts)
  );

  if (statsLoading || chartLoading || postsLoading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-32 w-32 border-b-2 border-indigo-600"></div>
      </div>
    );
  }

  const statCards = [
    {
      name: 'Total Regions',
      value: stats?.totalRegions || 0,
      icon: ChartBarIcon,
      color: 'bg-blue-500',
    },
    {
      name: 'Communities',
      value: stats?.totalCommunities || 0,
      icon: UsersIcon,
      color: 'bg-green-500',
    },
    {
      name: 'Posts Processed',
      value: stats?.totalPosts || 0,
      icon: DocumentTextIcon,
      color: 'bg-yellow-500',
    },
    {
      name: 'AI Analyses',
      value: stats?.aiAnalyses || 0,
      icon: CpuChipIcon,
      color: 'bg-purple-500',
    },
  ];

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-2xl font-bold text-gray-900">Dashboard</h1>
        <p className="mt-1 text-sm text-gray-500">
          Overview of your Postopus2 system
        </p>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
        {statCards.map((stat) => (
          <div key={stat.name} className="bg-white overflow-hidden shadow rounded-lg">
            <div className="p-5">
              <div className="flex items-center">
                <div className="flex-shrink-0">
                  <div className={`${stat.color} p-3 rounded-md`}>
                    <stat.icon className="h-6 w-6 text-white" />
                  </div>
                </div>
                <div className="ml-5 w-0 flex-1">
                  <dl>
                    <dt className="text-sm font-medium text-gray-500 truncate">
                      {stat.name}
                    </dt>
                    <dd className="text-lg font-medium text-gray-900">
                      {stat.value.toLocaleString()}
                    </dd>
                  </dl>
                </div>
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* Charts */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Posts Chart */}
        <div className="bg-white p-6 rounded-lg shadow">
          <h3 className="text-lg font-medium text-gray-900 mb-4">Posts & Analyses Trend</h3>
          <ResponsiveContainer width="100%" height={300}>
            <LineChart data={chartData}>
              <CartesianGrid strokeDasharray="3 3" />
              <XAxis dataKey="name" />
              <YAxis />
              <Tooltip />
              <Line type="monotone" dataKey="posts" stroke="#3B82F6" strokeWidth={2} />
              <Line type="monotone" dataKey="analyses" stroke="#10B981" strokeWidth={2} />
            </LineChart>
          </ResponsiveContainer>
        </div>

        {/* Activity Chart */}
        <div className="bg-white p-6 rounded-lg shadow">
          <h3 className="text-lg font-medium text-gray-900 mb-4">Monthly Activity</h3>
          <ResponsiveContainer width="100%" height={300}>
            <BarChart data={chartData}>
              <CartesianGrid strokeDasharray="3 3" />
              <XAxis dataKey="name" />
              <YAxis />
              <Tooltip />
              <Bar dataKey="posts" fill="#3B82F6" />
              <Bar dataKey="analyses" fill="#10B981" />
            </BarChart>
          </ResponsiveContainer>
        </div>
      </div>

      {/* Recent Posts */}
      <div className="bg-white shadow rounded-lg">
        <div className="px-6 py-4 border-b border-gray-200">
          <h3 className="text-lg font-medium text-gray-900">Recent Posts</h3>
        </div>
        <div className="divide-y divide-gray-200">
          {recentPosts?.map((post) => (
            <div key={post.id} className="px-6 py-4">
              <div className="flex items-center justify-between">
                <div className="flex-1 min-w-0">
                  <p className="text-sm font-medium text-gray-900 truncate">
                    {post.title}
                  </p>
                  <p className="text-sm text-gray-500">
                    {post.region} • {post.timestamp}
                  </p>
                </div>
                <div className="ml-4 flex-shrink-0">
                  <span className={`inline-flex px-2 py-1 text-xs font-semibold rounded-full ${
                    post.status === 'published' ? 'bg-green-100 text-green-800' :
                    post.status === 'analyzing' ? 'bg-yellow-100 text-yellow-800' :
                    'bg-gray-100 text-gray-800'
                  }`}>
                    {post.status}
                  </span>
                </div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
